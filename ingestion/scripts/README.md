# Scripts

Some references below point to material in the kit's development repository
(design decisions, the full changelog, the working notebook): they do not
travel with this repository, by a declared perimeter choice, not a broken
link.

The three generic stages of the ingestion pipeline. Stdlib-only Python 3,
deterministic, single-writer (serialize passes host-side).

| Script | Stage | Guard |
|--------|-------|-------|
| `wiki-novelty.py` | novelty diff over source units | deterministic, in front of the LLM |
| `wiki-links.py` | registry + the linker's `stage` write path | validated CLI (compose-stub) |
| `wiki-verify.py` | re-check + promote | deterministic, behind the LLM |
| `wiki-pipeline.py` | the three of them, in order, from one config | not a stage: the gesture |

Common flags: `--manifest wiki-ingest.json` (vocabulary), `--store` (live
JSONL, the source of truth: keep it under backup/VCS), `--staging`
(ephemeral JSONL scratch).

## The runner

`wiki-pipeline.py` is the entry point. It adds nothing to the engine: it
reads one host-owned config and calls the same functions the three scripts
call.

The config lives with the instance, not with the engine, so from here it
takes a path. (`--config` defaults to `wiki-pipeline.json` in the current
directory, which is the form for a caller that has already `cd`'d into the
instance — a cron job, typically.) From this directory:

```bash
python3 wiki-pipeline.py --config /your/tree/wiki-pipeline.json run        # 1 -> linker -> 3
python3 wiki-pipeline.py --config /your/tree/wiki-pipeline.json novelty    # stage 1 alone
python3 wiki-pipeline.py --config /your/tree/wiki-pipeline.json directive  # the linker prompt
python3 wiki-pipeline.py --config /your/tree/wiki-pipeline.json promote    # stage 3 alone
```

`run` needs `linker_cmd`: any command that takes the rendered directive on
stdin and stages edges (a `claude -p`, a cron turn on a hosted agent, a
person's shell). Without one, the same pass is `novelty` -> read what
`directive` prints -> stage -> `promote`; nothing else changes, because the
runner owns stages 1 and 3 either way.

**A pass runs from the config file's own directory**, and every relative path
in the file resolves against it. That includes the four `*_cmd` hooks: they
go through a shell, so `"./my-policy-gate"` means the one next to the config,
wherever the runner was invoked from. One rule for the whole file.

Config keys:

| Key | Default | What it is |
|---|---|---|
| `version` | `1` | the only value accepted; anything else is refused |
| `globs` | *(required)* | what a source unit is, relative to `root` |
| `store` | *(required)* | the live registry: put it where your backups are |
| `root` | `.` | the tree the units live under |
| `manifest` | `wiki-ingest.json` | the vocabulary |
| `state_dir` | `.ingest-state` | snapshot, bundle and staging: scratch, gitignore it |
| `tree` | `root` | what the linker may search for existing slugs |
| `filter_cmd` | `null` | eligibility, BEFORE the model reads anything |
| `policy_cmd` / `scrub_cmd` | `null` | the verifier's two injected gates |
| `allow_no_policy` / `allow_no_scrub` | `false` | running without a gate, said out loud |
| `hook_timeout` | `60` | seconds before a hook counts as wedged |
| `linker_cmd` | `null` | required by `run` only |

Unknown keys are refused, like the manifest's. The two opt-outs are checked
when the config LOADS, not at promote time: novelty advances the snapshot, so
a config that could never promote would consume a round of novelty before
anyone found out.

Exit codes, because this is the piece a host puts under a scheduler:

| Code | Meaning |
|---|---|
| 0 | the pass completed (drops at the gates are not failures) |
| 1 | `run` only: the linker command failed. Nothing was promoted and staging is left in place — `promote` finishes that pass, deleting staging drops it |
| 2 | configuration or usage: unknown key, missing opt-out, unreadable manifest, a glob that is absolute or escapes `root`, a directive template the runner cannot render |

The last machine-readable line is `WIKI-PIPELINE-OK stage=<cmd> ...`, in the
same `key=value` shape as the other stages' `WIKI-NOVELTY-OK` and
`WIKI-VERIFY-OK`. Everything above it is for a person.

See `../references/pipeline-contract.md` for the normative contract and
`SKILL.md` for the overview.

## Tests

This suite lives in the kit's development repository: `scripts/tests/` is a
dev-only directory and does not ship with the engine.

```bash
python3 -m unittest discover -s scripts/tests -t scripts/tests
```

Hermetic: tempdirs only, no network, hook commands are generated inline.
