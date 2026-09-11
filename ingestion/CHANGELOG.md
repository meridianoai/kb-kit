# Changelog

All notable changes to llm-wiki-ingest (the ingestion engine of this kit). Semver: MAJOR for contract breaks
(record shape, manifest fields, gate semantics), MINOR for new capabilities,
PATCH for fixes and doc corrections.

Some references below point to material in the kit's development repository
(design decisions, the full changelog, the working notebook): they do not
travel with this repository, by a declared perimeter choice, not a broken
link.

## 0.2.0 (2026-08-05)

MINOR by the rule at the top of this file — the directive template is not one
of the surfaces that make a MAJOR (record shape, manifest fields, gate
semantics) — **and still incompatible for anyone who has already rendered
that template**. The two statements are not in tension: the version tells you
whether the CONTRACT moved, the note below tells you whether YOUR copy needs
work. Here the answer is no and yes.

The engine had three stages and no gesture: they were invoked by hand, and
the only integration document described a reference shape generalized from
the origin. It now has one entry point, and it has been run over real
material.

- `wiki-pipeline.py`: one command per pass, from one host-owned config
  (`wiki-pipeline.json`). `run` does novelty -> `linker_cmd` -> verify;
  `novelty` / `directive` / `promote` are the same pass with a person in the
  middle. It holds no rule of its own and can be bypassed by invoking the
  three scripts directly. Unknown config keys are refused, like the
  manifest's.
- **The two verifier opt-outs are checked when the config loads**, not at
  promote time. Novelty advances the snapshot, so a config that could never
  promote would have consumed a round of novelty before anyone found out.
- **The linker no longer promotes** (template change, adapt a rendered
  copy): step 4 of `linker-directive.md` was "run `{VERIFY_CMD}`", which
  handed the model the verify command line including `--policy-cmd`,
  `--scrub-cmd` and their explicit opt-outs. The placeholder is gone;
  `{PROMOTION_NOTE}` replaces it and `{STAGE_CMD}` replaces the step-3
  command, which named a bare `wiki-links.py` with no interpreter and no
  path and was therefore not runnable as written. A host that still wants
  the model to promote says so in `{PROMOTION_NOTE}`.
- The runner refuses to render a template carrying a placeholder it cannot
  fill: an unsubstituted `{...}` reaching a model is an instruction it cannot
  follow and may improvise around.
- **A pass runs from the config file's own directory**, so a relative
  `policy_cmd` / `scrub_cmd` / `filter_cmd` / `linker_cmd` means the one next
  to the config, whatever directory the runner was invoked from. Without this
  the hooks were the one part of a config whose meaning depended on where the
  operator stood, and fail-closed would have dropped every edge as
  `hook-error` while the config looked right.
- **A pass always ends at the verifier**, including when there is nothing
  novel and the linker is skipped: staging left behind by an earlier failed
  linker must never be swept into a later pass without being named.
- A glob that is absolute or escapes `root` exits **2** (configuration), not
  1 (which this runner documents as "the linker command failed").
- The `WIKI-PIPELINE-OK` line is `key=value` like the other two stages':
  `linker=ok|failed|skipped`, not `linker=exit=0`.
- Contract, `README.md` and `scripts/README.md` updated; the suite covers the
  runner (config contract, rendering, who promotes, the failed-linker path).

## 0.1.0 (2026-07-16)

Initial extraction from rene-agent FEAT-051 pollination v2 (the P2.2/P2.3
subset, validated per-phase with live E2E runs on the origin's certifier
instance; it ships default-off there and has not yet run in continuous
production. The origin's P2.6 site-link enrichment is NOT part of this kit
because it is not built there either).

- `wiki-links.py`: manifest-driven typed-edge registry (assert / stage /
  retire / list), append-only JSONL with last-op-per-edge fold; node strings
  canonicalized on write (fullmatch parsing, rebuilt node ids).
- `wiki-novelty.py`: hash-snapshot novelty detector over glob-selected
  source units; excludes its own outputs, refuses out-of-root patterns, and
  offers `--filter-cmd` so eligibility can gate BEFORE the model reads
  anything (the origin's consent-side property).
- `wiki-verify.py`: gates re-checked from scratch (grammar incl. label
  re-normalization, provenance without legacy repair, injected
  `--policy-cmd`, injected JSON-protocol `--scrub-cmd`); hooks fail closed
  on crash/timeout (`hook-error` counter); running without hooks requires
  explicit `--allow-no-policy` / `--allow-no-scrub`.
- `references/`: pipeline contract, linker directive template, OpenClaw
  integration notes (incl. the TECH-078 / TECH-077 agent-config rules).
- `scripts/tests/`: hermetic suite.

Deviations from the origin, on purpose: validation exits 2 (the origin's
kb-links exits 1 on SystemExit-with-message); the staging fold does NOT
repair a missing subject_key (the origin's fold heals it), so the
provenance gate can actually fire on the model's proposals.
