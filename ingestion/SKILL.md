---
name: llm-wiki-ingest
description: An ingestion pattern for LLM-curated knowledge bases; an LLM linker bracketed by two deterministic guards (novelty detector in front, verifier behind), writing typed, provenance-carrying edges through a validated CLI into a staging area, promoted into an append-only registry only after re-checking. Ships the three generic scripts plus the integration contract for OpenClaw hosts. Extracted from rene-agent's interlink pipeline (validated end-to-end per phase on a live certifier instance; shipped default-off there, not yet in continuous production).
when_to_use: When an agent system must turn free-form source material (member profiles, notes, documents) into typed knowledge-base links WITHOUT trusting the model's output; when you need an append-only, foldable edge registry with provenance and revocability; when wiring an OpenClaw admin agent as the LLM linker of such a pipeline.
---

# llm-wiki-ingest

Some references below point to material in the kit's development repository
(design decisions, the full changelog, the working notebook): they do not
travel with this repository, by a declared perimeter choice, not a broken
link.

The ingestion engine of this kit.

The reusable ingestion pattern extracted from a community-KB system
(rene-agent, FEAT-051 "pollination v2"): an LLM bracketed by two
deterministic guards, writing to staging, promoted by a re-checking verifier,
over an append-only typed-edge registry. Honest maturity statement: in the
origin, each phase was validated with live end-to-end runs on a dedicated
certifier instance, and the surrounding machinery (guarded shared-tree
writes, the compose-stub write path, consent-gated projection v1) runs in
production; the v2 pipeline itself ships default-off and has not yet run
against continuous live member data. This kit carries the shape, and
injection points carry everything product-specific.

## The pipeline, in one paragraph

**novelty(diff) -> linker(LLM -> staging via typed CLI) -> verifier(re-check
grammar + injected policy predicate + injected scrub hook -> promote)**, over
an append-only typed-edge registry with an **injected node/edge vocabulary**
(the manifest), an **injected provenance requirement** (subject keys), and an
**injected discovery adapter** (how promoted edges become searchable is the
host's concern). Everything in bold is what the host supplies; everything
else is the kit.

## Load-bearing properties (do not trade these away)

1. **The model never writes the source of truth.** The linker's ONLY write
   path is `wiki-links.py stage`: a narrow, validated CLI, in the same
   grammar the live store uses, into an ephemeral staging file (the
   compose-stub pattern: give the model a typed helper, not raw JSON to
   author). The model's output is data to be verified, never a committed
   fact. It does not run the verifier either: promotion is the runner's, so
   the model never holds the flags that decide which gates are on.
2. **The verifier re-checks everything; the model's compliance is advisory.**
   Grammar and provenance are re-derived from the manifest and the record,
   the policy gate re-reads the host's source of truth (never the model's
   claim about it), and labels pass the host's scrubber or the edge drops.
3. **The novelty detector keeps the linker cheap and stateless.** Hash
   snapshots make each pass a diff, not the world; a crashed consumer loses
   one round and re-triggers on the next change, so no link is lost for good.
4. **The registry is append-only and folds.** Last op per edge wins; a retire
   hides, a re-assert revives, history stays; one malformed line never bricks
   the fold.

## Scripts

Paths below are relative to this directory (`ingestion/`), not to the repository root.

- `scripts/wiki-links.py`: the registry CLI (assert / stage / retire / list),
  vocabulary from `wiki-ingest.json`.
- `scripts/wiki-novelty.py`: the hash-snapshot diff over source-unit files.
- `scripts/wiki-verify.py`: the four-gate verifier with `--policy-cmd` and
  `--scrub-cmd` injection points; promotes survivors, clears staging.
- `scripts/wiki-pipeline.py`: the entry point. One config file, one pass:
  `run` chains the three through the host's `linker_cmd`, `novelty` /
  `directive` / `promote` are the same pass with a person in the middle. It
  adds no capability and no rule; the three stay usable on their own.

Stdlib-only Python, no daemon, no network. The hermetic suite for this kit
(`python3 -m unittest discover -s scripts/tests -t scripts/tests`) lives in
this kit's development repository at the repository **root** — `scripts/tests/`
there, not under `ingestion/` like every other path in this section.
`ingestion/scripts/tests/` is a separate, smaller suite scoped to the engine's
core; neither one ships with the engine.

## References

- [`references/pipeline-contract.md`](references/pipeline-contract.md): the
  full contract of the three stages, the record shape, crash semantics, and
  the injection points.
- [`references/linker-directive.md`](references/linker-directive.md): the
  prompt template for the LLM linker turn (the only LLM-facing piece), with
  the rules tuned against real model behavior in the origin's E2E runs.
- [`references/integration-openclaw.md`](references/integration-openclaw.md):
  wiring the pipeline into an OpenClaw instance (cron cadence, silent jobs,
  discovery via a projected page under a non-recursive index scope), plus two
  hard-won agent-configuration rules that apply to ANY OpenClaw host.

## Companion conventions: two profiles, one model

Trees this pipeline feeds are organized as typed nodes with typed,
provenance-carrying links. Two convention PROFILES exist (ADR 0003 records
the split and the planned convergence):

- the VAULT profile (`ontology/ontology.md` here, read from the repository
  root): Obsidian, wikilinks,
  schema.org bare-name frontmatter, for human-curated vaults;
- the EMBEDDING profile (rene-agent `conventions/LLM-WIKI.md` +
  `tools/llm-wiki.py`): non-recursive embedding index scopes, mandatory
  INDEX-pivot rows, section-12 provenance markers, consent gating; canonical
  for OpenClaw-hosted brains.

The engine requires neither: the manifest and the hooks are the only
contract. It interoperates with any tree that keeps typed nodes and slugs.

## Provenance of this kit

Extracted 2026-07-16 from the rene-agent template (a public-candidate repo,
possibly not yet public when you read this; the boundary is drawn in its
`design/interlink-pollination-portability.md`). The origin implementation is
consent-gated community software: eligibility is enforced BEFORE the model
reads anything (the origin's novelty pass enumerates consenting members
only; here, bind `--filter-cmd`) and AGAIN at promotion (`--policy-cmd`).
The verifier refuses to run without hooks unless you opt out explicitly
(`--allow-no-policy` / `--allow-no-scrub`): if you rebuild anything
person-derived on this kit, bring real gates, not the opt-outs.
