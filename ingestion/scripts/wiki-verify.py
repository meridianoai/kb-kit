#!/usr/bin/env python3
"""wiki-verify.py - the verifier of this kit (generic core).

The deterministic guard BEHIND the LLM linker. The linker proposes edges into
the STAGING store (wiki-links.py stage), never into the live one; this
zero-LLM pass stands between the model's proposals and the source-of-truth
registry. It re-checks every staged record against the rules the model was
ASKED to follow but is never TRUSTED to have followed, and promotes only the
survivors, dropping staging afterwards. The verifier's gates are the
contract; the model's compliance is advisory.

Per staged edge, four gates (the first two built in, the last two INJECTED by
the host, per the extraction seam):

  1. GRAMMAR: `from` a subject node, `to` a declared object node, `type`
     declared. Re-checked from the manifest, not trusted from staging.
     Labels are re-validated too (whitespace-collapsed, length-capped).
  2. PROVENANCE: the record carries a subject_key and it matches the `from`
     node. Staging is read WITHOUT the fold's legacy repair, so a proposal
     that lost its provenance is dropped, not silently healed.
  3. POLICY (--policy-cmd): the host's domain gate. The command receives the
     full record as JSON on stdin; exit 0 allows, non-zero drops. The origin
     binds this to a consent-ledger re-read; a generic host binds moderation
     state, an allowlist, anything. The linker's belief about policy is
     NEVER consulted: only this command. Running WITHOUT a policy gate is an
     explicit decision: pass --allow-no-policy or the run is refused. If you
     ingest anything person-derived, bring a real gate.
  4. SCRUB (--scrub-cmd): label hygiene. The command receives
     {"label_from": ..., "label_to": ...} as JSON on stdin and answers with
     the same JSON shape (scrubbed values) on stdout; a non-zero exit, or
     malformed output, means the edge is DROPPED rather than promoted with a
     leaky label. Running without it requires --allow-no-scrub.

A hook that crashes, times out (--hook-timeout, default 60s) or emits
non-UTF-8 drops the edge FAIL-CLOSED (counted as hook-error): a broken gate
must never become an open gate.

Promotion appends the surviving edges to the live store through the one
shared record shape (wiki-links.assert_record), then clears staging: staging
is scratch, re-created on the next linker pass. A re-run on cleared staging
is a no-op.

Exit 0 on any completed pass (prints WIKI-VERIFY-OK with per-reason drop
counters), 2 on usage/manifest errors. Stdlib only.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent


def _load_sibling(name: str, filename: str):
    spec = importlib.util.spec_from_file_location(name, _HERE / filename)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


wl = _load_sibling("wiki_links", "wiki-links.py")

DROP_REASONS = ("invalid-grammar", "missing-provenance", "policy-denied",
                "unscrubbable-label", "hook-error")


def _run_hook(cmd: str, stdin_text: str, timeout: float):
    """(exit_code, stdout) of a host hook. Any failure mode of the hook
    itself (timeout, undecodable output, spawn error) returns (None, "") so
    the caller drops the edge fail-closed: a broken gate is a closed gate."""
    try:
        proc = subprocess.run(cmd, shell=True, input=stdin_text,
                              capture_output=True, text=True, timeout=timeout)
    except (subprocess.TimeoutExpired, UnicodeDecodeError, OSError,
            ValueError):
        return None, ""
    return proc.returncode, proc.stdout


def _clean_label(value):
    """(label_or_None, ok). Whitespace-collapsed and length-capped, the same
    normalization the stage CLI applies; staging content is re-checked here
    because the verifier trusts nothing it did not compute itself."""
    if value is None:
        return None, True
    if not isinstance(value, str):
        return None, False
    value = " ".join(value.split())
    if not value:
        return None, True
    if len(value) > wl.LABEL_MAX:
        return None, False
    return value, True


def _scrub_labels(scrub_cmd, label_from, label_to, timeout):
    """(label_from, label_to, reason_or_None) after the host scrub hook.
    JSON in, JSON out; anything else drops the edge."""
    if not scrub_cmd or (label_from is None and label_to is None):
        return label_from, label_to, None
    rc, out = _run_hook(scrub_cmd, json.dumps(
        {"label_from": label_from, "label_to": label_to},
        ensure_ascii=False), timeout)
    if rc is None:
        return None, None, "hook-error"
    if rc != 0:
        return None, None, "unscrubbable-label"
    try:
        scrubbed = json.loads(out)
    except ValueError:
        return None, None, "hook-error"
    if not isinstance(scrubbed, dict):
        return None, None, "hook-error"
    lf, lf_ok = _clean_label(scrubbed.get("label_from"))
    lt, lt_ok = _clean_label(scrubbed.get("label_to"))
    if not (lf_ok and lt_ok):
        return None, None, "unscrubbable-label"
    return lf, lt, None


def verify_edge(manifest, edge, policy_cmd, scrub_cmd, timeout):
    """(clean_edge, None) if the edge passes every gate, else (None, reason)."""
    frm, to, etype = edge.get("from"), edge.get("to"), edge.get("type")
    key = wl.parse_subject_node(manifest, frm)
    if key is None or wl.parse_object_node(manifest, to) is None \
            or etype not in manifest["edge_types"]:
        return None, "invalid-grammar"
    label_from, lf_ok = _clean_label(edge.get("label_from"))
    label_to, lt_ok = _clean_label(edge.get("label_to"))
    if not (lf_ok and lt_ok):
        return None, "invalid-grammar"
    if edge.get("subject_key") != key:
        return None, "missing-provenance"
    if policy_cmd:
        rc, _ = _run_hook(policy_cmd,
                          json.dumps(edge, ensure_ascii=False, sort_keys=True),
                          timeout)
        if rc is None:
            return None, "hook-error"
        if rc != 0:
            return None, "policy-denied"
    label_from, label_to, reason = _scrub_labels(
        scrub_cmd, label_from, label_to, timeout)
    if reason:
        return None, reason
    return {**edge, "subject_key": key, "label_from": label_from,
            "label_to": label_to}, None


def run_verify(manifest, store: Path, staging: Path, policy_cmd, scrub_cmd,
               timeout: float, dry_run: bool) -> dict:
    # repair=False: a staged record that lost its subject_key must hit the
    # provenance gate, not be silently healed from `from` (the fold's repair
    # exists for legacy LIVE rows, not for the model's proposals).
    staged = [e for e in wl.fold(manifest, staging, repair=False).values()
              if not e.get("retired")]
    summary = {"staged": len(staged), "promoted": 0}
    summary.update({reason: 0 for reason in DROP_REASONS})
    for edge in staged:
        clean, reason = verify_edge(manifest, edge, policy_cmd, scrub_cmd,
                                    timeout)
        if reason:
            summary[reason] += 1
            continue
        if not dry_run:
            wl.append(store, wl.assert_record(
                clean["from"], clean["to"], clean["type"],
                clean["subject_key"], clean.get("label_from"),
                clean.get("label_to"),
                clean.get("weight", wl.DEFAULT_WEIGHT)))
        summary["promoted"] += 1
    if not dry_run and staged:
        wl.clear(staging)
    return summary


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--store", type=Path, required=True)
    ap.add_argument("--staging", type=Path, required=True)
    ap.add_argument("--policy-cmd", default=None,
                    help="host policy gate: record JSON on stdin, exit 0 "
                         "allows")
    ap.add_argument("--allow-no-policy", action="store_true",
                    help="explicitly run WITHOUT a policy gate (every "
                         "grammar-clean edge passes gate 3)")
    ap.add_argument("--scrub-cmd", default=None,
                    help="host label scrubber: {label_from, label_to} JSON "
                         "on stdin, same shape scrubbed on stdout, non-zero "
                         "exit drops the edge")
    ap.add_argument("--allow-no-scrub", action="store_true",
                    help="explicitly run WITHOUT a label scrubber")
    ap.add_argument("--hook-timeout", type=float, default=60.0,
                    help="seconds before a hook is considered wedged "
                         "(the edge then drops fail-closed)")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args(argv)
    if not args.policy_cmd and not args.allow_no_policy:
        print("refusing to run without a policy gate: pass --policy-cmd, or "
              "--allow-no-policy to opt out explicitly", file=sys.stderr)
        return 2
    if not args.scrub_cmd and not args.allow_no_scrub:
        print("refusing to run without a label scrubber: pass --scrub-cmd, "
              "or --allow-no-scrub to opt out explicitly", file=sys.stderr)
        return 2
    manifest, error = wl.load_manifest(args.manifest)
    if error:
        print(error, file=sys.stderr)
        return 2
    r = run_verify(manifest, args.store, args.staging, args.policy_cmd,
                   args.scrub_cmd, args.hook_timeout, args.dry_run)
    dry = "dry-run " if args.dry_run else ""
    print(f"WIKI-VERIFY-OK {dry}staged={r['staged']} promoted={r['promoted']} "
          f"dropped-grammar={r['invalid-grammar']} "
          f"dropped-provenance={r['missing-provenance']} "
          f"dropped-policy={r['policy-denied']} "
          f"dropped-label={r['unscrubbable-label']} "
          f"dropped-hook-error={r['hook-error']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
