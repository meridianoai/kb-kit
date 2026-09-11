#!/usr/bin/env python3
"""wiki-links.py - the typed-edge registry of this kit (generic core).

An append-only edge log for a wiki of entities that accrue typed,
provenance-carrying links over time. Extracted from a field-proven
implementation (rene-agent kb-links.py, FEAT-051 P2.2/P2.3); everything
product-specific is injected through the manifest and the verifier hooks, per
the extraction seam (design/interlink-pollination-portability.md in the source
repo):

  - the node and edge VOCABULARY comes from the manifest (wiki-ingest.json);
  - the POLICY gate (who may have live edges) is the verifier's --policy-cmd;
  - the SCRUB (label hygiene) is the verifier's --scrub-cmd;
  - the DISCOVERY adapter (how promoted edges become searchable) is the host's
    concern entirely: this registry is the truth, projections are derived.

Subcommands (stdlib only, deterministic, no LLM):

  assert --from <subject>:<key> --to <kind>:<slug> --type <edge-type>
         [--label-from <text>] [--label-to <text>] [--weight <float>]
      Append an edge event to the LIVE store. For trusted writers only.

  stage  (same arguments)
      Append the edge to the STAGING store instead. This is the ONLY write
      path an LLM linker gets (the compose-stub pattern): the model proposes
      through a validated CLI, never authors records by hand, and nothing it
      writes reaches the live store until wiki-verify.py promotes it.

  retire --from <node> --to <node> --type <edge-type>
      Append a retire event (the fold hides the edge; history stays).

  list [--json] [--staged]
      The folded current edges of the live (or staging) store.

Store format: one JSON object per line, op assert|retire, folded on read
(last op per edge wins; the first assert stamps `created`, the latest stamps
`last_seen`). Malformed lines are skipped: one bad line must never brick the
fold. Keep the store under version control or backup; it is the source of
truth for the links.

Exit codes: 0 ok, 2 validation or usage error.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

MANIFEST_NAME = "wiki-ingest.json"

DEFAULT_MANIFEST = {
    "version": 1,
    "subject_kind": "member",
    "subject_key_pattern": r"^[a-z][a-z0-9-]{1,63}$",
    "object_kinds": ["session", "theme", "skill"],
    "edge_types": ["interested-in", "spoke-at", "attended", "asked-about",
                   "offers-skill", "feedback-on"],
}

SLUG_RE = re.compile(r"^[a-z0-9][a-z0-9-]{0,63}$")
LABEL_MAX = 120
WEIGHT_MAX = 1e6
DEFAULT_WEIGHT = 1.0


def load_manifest(path: Path):
    """(manifest, error). Unknown fields are an error so drift stays visible."""
    try:
        declared = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        return None, f"{path}: unreadable or invalid JSON: {exc}"
    if not isinstance(declared, dict):
        return None, f"{path}: must be a JSON object"
    unknown = sorted(set(declared) - set(DEFAULT_MANIFEST))
    if unknown:
        return None, f"{path}: unknown fields: {', '.join(unknown)}"
    manifest = dict(DEFAULT_MANIFEST)
    manifest.update(declared)
    if not isinstance(manifest["subject_kind"], str) \
            or not manifest["subject_kind"]:
        return None, f"{path}: subject_kind must be a non-empty string"
    if not isinstance(manifest["subject_key_pattern"], str):
        return None, f"{path}: subject_key_pattern must be a string"
    try:
        re.compile(manifest["subject_key_pattern"])
    except (re.error, TypeError) as exc:
        return None, f"{path}: subject_key_pattern invalid: {exc}"
    for field in ("object_kinds", "edge_types"):
        value = manifest[field]
        if (not isinstance(value, list) or not value
                or not all(isinstance(v, str) and v for v in value)):
            return None, f"{path}: {field} must be a non-empty string list"
    return manifest, None


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


# --------------------------------------------------------------------------
# Grammar (manifest-driven)
# --------------------------------------------------------------------------
def parse_subject_node(manifest, value):
    """The subject key for a `<subject_kind>:<key>` node, else None.
    fullmatch: a trailing newline or a partial prefix hit must not mint a
    second identity for the same edge."""
    prefix = manifest["subject_kind"] + ":"
    if not isinstance(value, str) or not value.startswith(prefix):
        return None
    key = value[len(prefix):]
    return key if re.fullmatch(manifest["subject_key_pattern"], key) else None


def parse_object_node(manifest, value):
    """(kind, slug) for a declared `<kind>:<slug>` node, else None."""
    if not isinstance(value, str) or ":" not in value:
        return None
    kind, _, slug = value.partition(":")
    if kind not in manifest["object_kinds"] or not SLUG_RE.fullmatch(slug):
        return None
    return kind, slug


def _fail(msg: str):
    """Print a validation error and exit 2 (the documented contract)."""
    print(msg, file=sys.stderr)
    raise SystemExit(2)


def validate_edge_fields(manifest, frm, to, etype):
    """(key, canonical_from, canonical_to) for a valid edge, else exit 2.
    The CANONICAL node strings (rebuilt from the parsed pieces) are what the
    store receives: the raw CLI values never reach a record."""
    key = parse_subject_node(manifest, frm)
    if key is None:
        _fail(f"invalid --from {frm!r}: expected "
              f"{manifest['subject_kind']}:<key matching "
              f"{manifest['subject_key_pattern']}>")
    obj = parse_object_node(manifest, to)
    if obj is None:
        _fail(f"invalid --to {to!r}: expected "
              f"<{'|'.join(manifest['object_kinds'])}>:<slug> "
              "(slug: [a-z0-9][a-z0-9-]{0,63})")
    if etype not in manifest["edge_types"]:
        _fail(f"invalid --type {etype!r}: one of "
              f"{', '.join(manifest['edge_types'])}")
    return key, f"{manifest['subject_kind']}:{key}", f"{obj[0]}:{obj[1]}"


def validate_label(value):
    if value is None:
        return None
    value = " ".join(str(value).split())
    if not value:
        return None
    if len(value) > LABEL_MAX:
        _fail(f"invalid label: <= {LABEL_MAX} chars after collapse")
    return value


def validate_weight(value):
    try:
        w = float(value)
    except (TypeError, ValueError):
        _fail(f"invalid --weight {value!r}: a number in (0, {WEIGHT_MAX}]")
        return None  # unreachable
    if not (0 < w <= WEIGHT_MAX):
        _fail(f"invalid --weight {value!r}: a number in (0, {WEIGHT_MAX}]")
    return w


def edge_key(frm, to, etype) -> str:
    return f"{frm}\t{etype}\t{to}"


def assert_record(frm, to, etype, key, label_from, label_to, weight) -> dict:
    """The single assert event shape shared by assert, stage and the
    verifier's promotion, so the three can never drift apart."""
    return {
        "op": "assert", "id": edge_key(frm, to, etype), "ts": now_iso(),
        "from": frm, "to": to, "type": etype, "subject_key": key,
        "label_from": label_from, "label_to": label_to, "weight": weight,
    }


# --------------------------------------------------------------------------
# Store
# --------------------------------------------------------------------------
def append(path: Path, record: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "a", encoding="utf-8") as fh:
        fh.write(json.dumps(record, ensure_ascii=False, sort_keys=True) + "\n")


def fold(manifest, path: Path, repair: bool = True) -> dict:
    """edge_key -> folded edge. Last op per edge wins; malformed, unknown-op
    or grammar-invalid rows are skipped (append-only forever). repair=True
    heals a missing subject_key from the `from` node (legacy LIVE rows);
    the verifier reads STAGING with repair=False so a proposal that lost its
    provenance hits the gate instead of being silently healed."""
    edges: dict[str, dict] = {}
    if not path.is_file():
        return edges
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        if not isinstance(rec, dict):
            continue
        op, frm, to, etype = (rec.get("op"), rec.get("from"),
                              rec.get("to"), rec.get("type"))
        if op not in ("assert", "retire"):
            continue
        if parse_subject_node(manifest, frm) is None \
                or parse_object_node(manifest, to) is None \
                or etype not in manifest["edge_types"]:
            continue
        k = edge_key(frm, to, etype)
        ts = rec.get("ts")
        if op == "assert":
            prev = edges.get(k)
            created = prev["created"] if prev and prev.get("created") else ts
            edges[k] = {
                "from": frm, "to": to, "type": etype,
                "subject_key": rec.get("subject_key")
                or (parse_subject_node(manifest, frm) if repair else None),
                "label_from": rec.get("label_from"),
                "label_to": rec.get("label_to"),
                "weight": rec.get("weight", DEFAULT_WEIGHT),
                "created": created, "last_seen": ts, "retired": False,
            }
        elif k in edges:
            edges[k]["retired"] = True
            edges[k]["last_seen"] = ts
    return edges


def current_edges(manifest, path: Path) -> list:
    live = [e for e in fold(manifest, path).values() if not e.get("retired")]
    live.sort(key=lambda e: (e["subject_key"], e["to"], e["type"]))
    return live


def clear(path: Path) -> None:
    try:
        path.unlink()
    except OSError:
        pass


# --------------------------------------------------------------------------
# CLI
# --------------------------------------------------------------------------
def _record_from_args(manifest, args) -> dict:
    key, frm, to = validate_edge_fields(manifest, args.frm, args.to,
                                        args.type)
    return assert_record(
        frm, to, args.type, key, validate_label(args.label_from),
        validate_label(args.label_to),
        validate_weight(args.weight) if args.weight is not None
        else DEFAULT_WEIGHT)


def build_parser() -> argparse.ArgumentParser:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--manifest", type=Path, required=True,
                    help=f"path to {MANIFEST_NAME}")
    ap.add_argument("--store", type=Path, required=True,
                    help="the live edge log (JSONL)")
    ap.add_argument("--staging", type=Path, default=None,
                    help="the staging edge log (required by stage / "
                         "list --staged)")
    sub = ap.add_subparsers(dest="cmd", required=True)

    def _edge_args(sp):
        sp.add_argument("--from", dest="frm", required=True)
        sp.add_argument("--to", required=True)
        sp.add_argument("--type", required=True)
        sp.add_argument("--label-from", dest="label_from")
        sp.add_argument("--label-to", dest="label_to")
        sp.add_argument("--weight")

    _edge_args(sub.add_parser("assert"))
    _edge_args(sub.add_parser("stage"))

    r = sub.add_parser("retire")
    r.add_argument("--from", dest="frm", required=True)
    r.add_argument("--to", required=True)
    r.add_argument("--type", required=True)

    ls = sub.add_parser("list")
    ls.add_argument("--json", action="store_true")
    ls.add_argument("--staged", action="store_true")
    return ap


def main(argv=None) -> int:
    args = build_parser().parse_args(argv)
    manifest, error = load_manifest(args.manifest)
    if error:
        print(error, file=sys.stderr)
        return 2

    if args.cmd in ("assert", "stage"):
        record = _record_from_args(manifest, args)
        if args.cmd == "stage":
            if args.staging is None:
                print("stage requires --staging", file=sys.stderr)
                return 2
            append(args.staging, record)
            print(f"WIKI-LINK-STAGED {record['from']} {record['type']} "
                  f"{record['to']}")
        else:
            append(args.store, record)
            print(f"WIKI-LINK-ASSERTED {record['from']} {record['type']} "
                  f"{record['to']}")
        return 0

    if args.cmd == "retire":
        _key, frm, to = validate_edge_fields(manifest, args.frm, args.to,
                                             args.type)
        append(args.store, {"op": "retire",
                            "id": edge_key(frm, to, args.type),
                            "ts": now_iso(), "from": frm, "to": to,
                            "type": args.type})
        print(f"WIKI-LINK-RETIRED {frm} {args.type} {to}")
        return 0

    # list
    source = args.staging if args.staged else args.store
    if source is None:
        print("list --staged requires --staging", file=sys.stderr)
        return 2
    edges = current_edges(manifest, source)
    if args.json:
        print(json.dumps(edges, ensure_ascii=False, indent=2, sort_keys=True))
    elif not edges:
        print("(no links)")
    else:
        for e in edges:
            print(f"{e['from']} | {e['type']} | {e['to']} | "
                  f"weight={e['weight']} | last_seen={e['last_seen']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
