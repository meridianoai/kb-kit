#!/usr/bin/env python3
"""wiki-pipeline.py - one command for one ingestion pass (generic core).

The three stages exist and each does its job; what did not exist is the gesture
that runs them in order with the host's own wiring. This is that gesture. It
adds no capability to the engine: it reads ONE configuration file that belongs
to the host, calls the same functions the three scripts call, and reports what
each stage did.

    wiki-pipeline.py --config <file> novelty     stage 1 only
    wiki-pipeline.py --config <file> directive   render the linker prompt
    wiki-pipeline.py --config <file> promote     stage 3 only
    wiki-pipeline.py --config <file> run         1 -> linker_cmd -> 3

WHO RUNS THE VERIFIER, and why it is not the model. The shipped directive used
to end by telling the linker to run the verifier itself, which meant handing
the model the full verify command line INCLUDING --policy-cmd, --scrub-cmd and
their explicit opt-outs. A model that "helps" by adjusting a flag turns the
host's explicit decision into the model's. Here the runner owns stages 1 and 3
and the model only ever calls `wiki-links.py stage`, so the opt-outs stay where
the host wrote them.

WHAT THE HOST STILL OWNS. Cadence, mutual exclusion and retry are not here (the
contract says so and that has not changed): this command runs ONE pass when
someone or something invokes it. The policy gate, the scrubber, the eligibility
filter and the linker itself are commands the config names; the kit never
supplies them.

THE SNAPSHOT ADVANCES IN STAGE 1. A pass that fails after novelty has already
consumed that round's novelty: re-running `novelty` on an unchanged corpus
reports novel=0. This is the contract's crash semantics ("re-trigger on
change") and it is deliberate, but on a corpus that does NOT change it means
the material is only lost, never re-offered. The recovery is on disk and needs
no flag: the bundle is still there, so `directive` re-renders from it and
`promote` finishes the pass. `run` finishes it too, because a pass always ends
at the verifier even when the linker is skipped: staging left behind must
never be swept into a later pass without being named. Deleting the snapshot
re-offers everything.

Exit codes: 0 ok, 1 the linker command failed (staging left for inspection,
nothing promoted), 2 usage or configuration error. Stdlib only.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent
DIRECTIVE = _HERE.parent / "references" / "linker-directive.md"


def _load_sibling(name: str, filename: str):
    spec = importlib.util.spec_from_file_location(name, _HERE / filename)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


wl = _load_sibling("wiki_links", "wiki-links.py")
wn = _load_sibling("wiki_novelty", "wiki-novelty.py")
wv = _load_sibling("wiki_verify", "wiki-verify.py")

# Every key a config may carry, with its default. None for globs and store
# means "required": the host must say what a unit is and where the truth
# lives, because neither has a defensible default.
DEFAULT_CONFIG = {
    "version": 1,
    "root": ".",
    "globs": None,
    "manifest": "wiki-ingest.json",
    "state_dir": ".ingest-state",
    "store": None,
    "tree": None,
    "filter_cmd": None,
    "policy_cmd": None,
    "scrub_cmd": None,
    "allow_no_policy": False,
    "allow_no_scrub": False,
    "hook_timeout": 60.0,
    "linker_cmd": None,
}

PATH_KEYS = ("root", "manifest", "state_dir", "store", "tree")
CMD_KEYS = ("filter_cmd", "policy_cmd", "scrub_cmd", "linker_cmd")


def load_config(path: Path):
    """(config, error). Paths are resolved against the config file's own
    directory, so the same file works from any working directory and travels
    with the instance. Unknown fields are refused, like the manifest's, so
    drift between a host's config and this runner stays visible instead of
    being silently ignored."""
    try:
        declared = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        return None, f"{path}: unreadable or invalid JSON: {exc}"
    if not isinstance(declared, dict):
        return None, f"{path}: must be a JSON object"
    unknown = sorted(set(declared) - set(DEFAULT_CONFIG))
    if unknown:
        return None, f"{path}: unknown fields: {', '.join(unknown)}"
    cfg = dict(DEFAULT_CONFIG)
    cfg.update(declared)

    if cfg["version"] != 1:
        return None, f"{path}: version must be 1"
    globs = cfg["globs"]
    if (not isinstance(globs, list) or not globs
            or not all(isinstance(g, str) and g for g in globs)):
        return None, f"{path}: globs must be a non-empty string list"
    if not isinstance(cfg["store"], str) or not cfg["store"]:
        return None, f"{path}: store is required (the live registry path)"
    for key in PATH_KEYS:
        value = cfg[key]
        if value is not None and (not isinstance(value, str) or not value):
            return None, f"{path}: {key} must be a non-empty string"
    for key in CMD_KEYS:
        if cfg[key] is not None and not isinstance(cfg[key], str):
            return None, f"{path}: {key} must be a string or null"
    for key in ("allow_no_policy", "allow_no_scrub"):
        if not isinstance(cfg[key], bool):
            return None, f"{path}: {key} must be true or false"
    try:
        cfg["hook_timeout"] = float(cfg["hook_timeout"])
    except (TypeError, ValueError):
        return None, f"{path}: hook_timeout must be a number"

    # The verifier refuses to run without a gate unless the opt-out is
    # explicit. Checking it HERE, not at promote time, is the point: novelty
    # advances the snapshot, so a config that can never promote would consume
    # a round of novelty before anyone found out.
    if not cfg["policy_cmd"] and not cfg["allow_no_policy"]:
        return None, (f"{path}: no policy gate: set policy_cmd, or "
                      '"allow_no_policy": true to opt out explicitly')
    if not cfg["scrub_cmd"] and not cfg["allow_no_scrub"]:
        return None, (f"{path}: no label scrubber: set scrub_cmd, or "
                      '"allow_no_scrub": true to opt out explicitly')

    base = path.resolve().parent
    cfg["config_dir"] = base
    for key in PATH_KEYS:
        if cfg[key] is not None:
            cfg[key] = (base / cfg[key]).resolve()
    if cfg["tree"] is None:
        cfg["tree"] = cfg["root"]
    state = cfg["state_dir"]
    cfg["snapshot"] = state / "novelty-snapshot.json"
    cfg["bundle"] = state / "novelty-bundle.json"
    cfg["staging"] = state / "staging.jsonl"
    return cfg, None


def render_directive(cfg, template_text: str):
    """(prompt, error). The prompt is the part of the template BELOW its `---`
    separator; above it is documentation for whoever wires the pipeline, and
    sending that to the model would be sending it instructions meant for its
    operator."""
    parts = template_text.split("\n---\n", 1)
    if len(parts) != 2:
        return None, (f"{DIRECTIVE}: no `---` separator between the "
                      "placeholder notes and the prompt body")
    stage_cmd = (f"{sys.executable} {_HERE / 'wiki-links.py'} "
                 f"--manifest {cfg['manifest']} --store {cfg['store']} "
                 f"--staging {cfg['staging']} stage")
    values = {
        "BUNDLE": str(cfg["bundle"]),
        "MANIFEST": str(cfg["manifest"]),
        "TREE": str(cfg["tree"]),
        "STAGE_CMD": stage_cmd,
        "PROMOTION_NOTE":
            "Do NOT run the verifier and do NOT touch the live store: the "
            "pipeline runner promotes after your turn, with the host's own "
            "policy and scrub hooks. Drops there are EXPECTED and you will "
            "not see them. Do not pre-check policy: you do not know it.",
    }
    prompt = parts[1]
    for name, value in values.items():
        prompt = prompt.replace("{" + name + "}", value)
    leftover = sorted(set(_placeholders(prompt)))
    if leftover:
        return None, (f"{DIRECTIVE}: placeholders this runner does not "
                      f"substitute: {', '.join(leftover)}")
    return prompt, None


def _placeholders(text: str):
    """The `{UPPER_SNAKE}` tokens left in a rendered prompt. A template that
    grows a placeholder the runner does not know must fail loudly: an
    unsubstituted `{VERIFY_CMD}` reaching a model is an instruction it cannot
    follow and may improvise around."""
    out, i = [], 0
    while True:
        start = text.find("{", i)
        if start < 0:
            return out
        end = text.find("}", start)
        if end < 0:
            return out
        token = text[start + 1:end]
        if token and all(c.isupper() or c == "_" for c in token):
            out.append("{" + token + "}")
        i = end + 1


def _staged_counts(manifest, staging: Path):
    """(records, edges): how many lines are in staging, and how many edges the
    fold makes of them. Reporting only the second would hide the gap, and the
    gap is the only thing on screen that can betray a row the fold DISCARDED:
    the fold skips malformed JSON, unknown ops and any row whose nodes or type
    fail the manifest, silently and without a counter, so `staged` in the
    verifier's own line is already short of the file. A gap here is a
    duplicate (which the directive forbids), a retire, or one of those."""
    records = 0
    if staging.is_file():
        for line in staging.read_text(encoding="utf-8").splitlines():
            if line.strip():
                records += 1
    edges = [e for e in wl.fold(manifest, staging, repair=False).values()
             if not e.get("retired")]
    return records, len(edges)


def do_novelty(cfg):
    """(summary, error). A glob that is absolute or escapes `root` is refused
    by the novelty pass, and that is a CONFIGURATION error like the ones
    load_config catches, not a stage that failed: it has to exit 2. Letting
    the exception out would exit 1, the code this runner documents as "the
    linker command failed", with a recovery note about staging that has
    nothing to do with it."""
    try:
        return wn.run_novelty(cfg["root"], cfg["globs"], cfg["snapshot"],
                              cfg["bundle"], wn.now_iso(),
                              cfg["filter_cmd"]), None
    except wn.GlobUsageError as exc:
        return None, str(exc)


def do_promote(cfg, manifest, dry_run: bool) -> dict:
    return wv.run_verify(manifest, cfg["store"], cfg["staging"],
                         cfg["policy_cmd"], cfg["scrub_cmd"],
                         cfg["hook_timeout"], dry_run)


def _report_novelty(r):
    print(f"novelty   units={r['units']} novel={r['novel']} "
          f"filtered={r['filtered']}")


def _report_verify(r, dry_run):
    dry = "dry-run " if dry_run else ""
    print(f"verify    {dry}staged={r['staged']} promoted={r['promoted']} "
          f"dropped-grammar={r['invalid-grammar']} "
          f"dropped-provenance={r['missing-provenance']} "
          f"dropped-policy={r['policy-denied']} "
          f"dropped-label={r['unscrubbable-label']} "
          f"dropped-hook-error={r['hook-error']}")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--config", type=Path, default=Path("wiki-pipeline.json"),
                    help="the host's pipeline configuration (default: "
                         "./wiki-pipeline.json)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("novelty", help="stage 1 only: diff and write the bundle")
    sub.add_parser("directive", help="render the linker prompt for the "
                                     "bundle currently on disk")
    p = sub.add_parser("promote", help="stage 3 only: verify and promote")
    p.add_argument("--dry-run", action="store_true")
    r = sub.add_parser("run", help="stage 1, the linker command, stage 3")
    r.add_argument("--dry-run", action="store_true")
    args = ap.parse_args(argv)

    cfg, error = load_config(args.config)
    if error:
        print(error, file=sys.stderr)
        return 2
    if not cfg["root"].is_dir():
        print(f"{args.config}: root is not a directory: {cfg['root']}",
              file=sys.stderr)
        return 2
    manifest, error = wl.load_manifest(cfg["manifest"])
    if error:
        print(error, file=sys.stderr)
        return 2

    try:
        template = DIRECTIVE.read_text(encoding="utf-8")
    except OSError as exc:
        print(f"{DIRECTIVE}: unreadable: {exc}", file=sys.stderr)
        return 2
    prompt, error = render_directive(cfg, template)
    if error:
        print(error, file=sys.stderr)
        return 2

    if args.cmd == "directive":
        print(prompt)
        return 0

    # A pass RUNS from the config's directory, which is the same place its
    # paths resolve against. Without this the four `*_cmd` hooks would be the
    # one part of a config that means something different depending on where
    # the operator happened to stand: they run through a shell with no cwd of
    # their own, so a `"policy_cmd": "./my-gate"` written next to the config
    # would simply not be found, and fail-closed would drop EVERY edge as
    # hook-error. One rule for the whole file, or the file has two.
    previous = Path.cwd()
    os.chdir(cfg["config_dir"])
    try:
        return _execute(args, cfg, manifest, prompt)
    finally:
        os.chdir(previous)


def _execute(args, cfg, manifest, prompt) -> int:
    print(f"== wiki-pipeline {args.cmd}: {args.config} ==")

    if args.cmd == "novelty":
        r, error = do_novelty(cfg)
        if error:
            print(error, file=sys.stderr)
            return 2
        _report_novelty(r)
        print(f"bundle    {cfg['bundle']}")
        print(f"WIKI-PIPELINE-OK stage=novelty novel={r['novel']}")
        return 0

    if args.cmd == "promote":
        records, edges = _staged_counts(manifest, cfg["staging"])
        print(f"staged    records={records} edges={edges}")
        v = do_promote(cfg, manifest, args.dry_run)
        _report_verify(v, args.dry_run)
        print(f"store     {cfg['store']} "
              f"({len(wl.current_edges(manifest, cfg['store']))} live edges)")
        print(f"WIKI-PIPELINE-OK stage=promote promoted={v['promoted']}")
        return 0

    # run
    if not cfg["linker_cmd"]:
        print(f"{args.config}: run needs linker_cmd (the command that reads "
              "the directive on stdin and stages edges). Without one, use "
              "novelty -> directive -> promote.", file=sys.stderr)
        return 2
    n, error = do_novelty(cfg)
    if error:
        print(error, file=sys.stderr)
        return 2
    _report_novelty(n)
    # The human line carries the linker's exit code; the WIKI-PIPELINE-OK line
    # carries a token, because that line is key=value and `linker=exit=0` is
    # not (the other two stages' OK lines have kept that shape since 0.1.0).
    linker_state = "skipped"
    if n["novel"] == 0:
        # An empty pass is a valid pass (the directive says so). Spending a
        # model turn to be told there is nothing to read is not. The pass
        # still ENDS at the verifier: skipping promotion here would let
        # staging left behind by an earlier failed linker sit unmentioned
        # until some later pass swept it in without saying so.
        print("linker    skipped (nothing novel)")
    else:
        proc = subprocess.run(cfg["linker_cmd"], shell=True, input=prompt,
                              text=True)
        linker_state = "ok" if proc.returncode == 0 else "failed"
        print(f"linker    exit={proc.returncode}")
        if proc.returncode != 0:
            records, edges = _staged_counts(manifest, cfg["staging"])
            print(f"staged    records={records} edges={edges} (left in place)")
            print("WIKI-PIPELINE-FAIL the linker command failed; nothing was "
                  "promoted. Inspect staging, then `promote` to finish this "
                  "pass or delete staging to drop it.", file=sys.stderr)
            return 1
    records, edges = _staged_counts(manifest, cfg["staging"])
    print(f"staged    records={records} edges={edges}")
    v = do_promote(cfg, manifest, args.dry_run)
    _report_verify(v, args.dry_run)
    print(f"store     {cfg['store']} "
          f"({len(wl.current_edges(manifest, cfg['store']))} live edges)")
    print(f"WIKI-PIPELINE-OK stage=run promoted={v['promoted']} "
          f"linker={linker_state}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
