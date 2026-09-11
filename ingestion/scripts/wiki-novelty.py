#!/usr/bin/env python3
"""wiki-novelty.py - the novelty detector of this kit (generic core).

The deterministic guard IN FRONT of the LLM linker. Making the linker re-read
every source unit on every pass would be slow and would burn tokens
re-deciding links that have not changed; this zero-LLM pass hash-snapshots
each source unit and emits a bundle of ONLY the units whose content is new or
changed since the last pass, so the linker sees a diff, not the world.

Generic binding of "what is a source unit": a file under --root matching one
of the --glob patterns. The host injects its own notion of a unit by choosing
the globs (the origin bound units to member profile files; a generic wiki
binds them to node files, mailboxes, export dumps, whatever changes).

ELIGIBILITY GATES BEFORE THE MODEL TOO. In the origin, the novelty pass
enumerates CONSENTING members only: a non-eligible unit never even reaches
the linker, so the model never READS it (the verify-side policy gate alone
would only stop promotion, after exposure). The generic equivalent is
--filter-cmd: a host command run once per candidate unit with the unit's
relative path on stdin; exit 0 includes it, non-zero (or any hook failure)
EXCLUDES it, fail-closed. If your units carry personal or gated data, bind
this hook (or point the globs only at eligible material); do not rely on the
verifier alone.

Each pass:
  1. Enumerate the unit files (sorted, deterministic).
  2. Hash each unit's content (sha256).
  3. Diff against the previous snapshot: new or changed hash = novel. The
     FIRST pass (no snapshot) treats every unit as novel: initial population
     is the point.
  4. Write the bundle (novel units with their content) and advance the
     snapshot, both atomically.

Crash semantics (inherited from the origin, keep them): the snapshot advances
when the bundle is written, so a consumer that crashes AFTER this pass loses
that round's novelty and re-triggers on the unit's next change. It is a
best-effort enrichment pass; no link is lost for good. Serialize passes
host-side (the origin runs under a cron flock); this script assumes a single
writer.

Exit 0 on any completed pass (prints WIKI-NOVELTY-OK with counters).
Stdlib only.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def atomic_write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(content, encoding="utf-8")
    os.replace(tmp, path)


def load_snapshot(path: Path) -> dict:
    """The previous pass's per-unit hashes, or {} when there is none / it is
    unreadable / a future version (treated as the FIRST pass: all novel)."""
    try:
        obj = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}
    if not isinstance(obj, dict) or obj.get("version") != 1:
        return {}
    hashes = obj.get("hashes")
    return hashes if isinstance(hashes, dict) else {}


class GlobUsageError(Exception):
    """A pattern the pass must refuse loudly (absolute, or escaping --root):
    host misconfiguration must stay visible, never silently skipped."""


def unit_files(root: Path, globs, excluded) -> list:
    seen = set()
    for pattern in globs:
        try:
            matches = list(root.glob(pattern))
        except (ValueError, NotImplementedError) as exc:
            raise GlobUsageError(f"invalid --glob {pattern!r}: {exc}")
        for path in matches:
            if not path.is_file():
                continue
            try:
                rel = path.relative_to(root)
            except ValueError:
                rel = None
            if rel is None or ".." in rel.parts:
                # relative_to is lexical: root/../x still "starts with" root,
                # so the .. check is load-bearing, not belt-and-braces.
                raise GlobUsageError(
                    f"--glob {pattern!r} matches outside --root: {path}")
            if path.resolve() in excluded:
                continue
            seen.add(path)
    return sorted(seen)


def _unit_included(filter_cmd, rel: str) -> bool:
    """The host eligibility hook, fail-closed: any hook failure excludes."""
    if not filter_cmd:
        return True
    try:
        proc = subprocess.run(filter_cmd, shell=True, input=rel + "\n",
                              capture_output=True, text=True, timeout=60)
    except (subprocess.TimeoutExpired, UnicodeDecodeError, OSError,
            ValueError):
        return False
    return proc.returncode == 0


def run_novelty(root: Path, globs, snapshot_path: Path, bundle_path: Path,
                now: str, filter_cmd=None) -> dict:
    prev = load_snapshot(snapshot_path)
    cur_hashes = {}
    novel = []
    filtered = 0
    # The pass's own outputs (and their tmp twins) are never source units,
    # or a root-covering glob feeds the pass its own product forever.
    excluded = set()
    for out in (snapshot_path, bundle_path):
        excluded.add(out.resolve())
        excluded.add(out.with_suffix(out.suffix + ".tmp").resolve())
    for path in unit_files(root, globs, excluded):
        rel = path.relative_to(root).as_posix()
        if not _unit_included(filter_cmd, rel):
            filtered += 1
            continue
        try:
            content = path.read_text(encoding="utf-8")
        except OSError:
            continue  # best-effort per unit, never fatal
        digest = hashlib.sha256(content.encode("utf-8")).hexdigest()
        cur_hashes[rel] = digest
        if prev.get(rel) != digest:
            novel.append({"unit": rel, "content": content})

    bundle = {"version": 1, "generated_at": now,
              "units": sorted(novel, key=lambda u: u["unit"])}
    atomic_write(bundle_path,
                 json.dumps(bundle, sort_keys=True, indent=2,
                            ensure_ascii=False) + "\n")
    atomic_write(snapshot_path,
                 json.dumps({"version": 1, "generated_at": now,
                             "hashes": cur_hashes}, sort_keys=True,
                            indent=2) + "\n")
    return {"units": len(cur_hashes), "novel": len(novel),
            "filtered": filtered}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", type=Path, required=True,
                    help="the tree the source units live under")
    ap.add_argument("--glob", action="append", required=True,
                    help="unit pattern relative to --root (repeatable), "
                         "e.g. 'member-profile/*.md'")
    ap.add_argument("--snapshot", type=Path, required=True,
                    help="the per-unit hash snapshot this pass diffs against")
    ap.add_argument("--bundle", type=Path, required=True,
                    help="where to write the novelty bundle for the linker")
    ap.add_argument("--filter-cmd", default=None,
                    help="host eligibility hook: unit relative path on "
                         "stdin, exit 0 includes; any failure EXCLUDES "
                         "(fail-closed). Bind it when units carry personal "
                         "or gated data.")
    ap.add_argument("--now", default=None,
                    help="UTC timestamp for this pass (default: now)")
    args = ap.parse_args(argv)
    root = args.root.resolve()
    if not root.is_dir():
        print(f"not a directory: {args.root}", file=sys.stderr)
        return 2
    try:
        result = run_novelty(root, args.glob, args.snapshot, args.bundle,
                             args.now or now_iso(), args.filter_cmd)
    except GlobUsageError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    print(f"WIKI-NOVELTY-OK units={result['units']} novel={result['novel']} "
          f"filtered={result['filtered']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
