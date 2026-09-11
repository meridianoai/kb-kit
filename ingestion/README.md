# llm-wiki-ingest

Some references below point to material in the kit's development repository
(design decisions, the full changelog, the working notebook): they do not
travel with this repository, by a declared perimeter choice, not a broken
link.

The ingestion engine of [this kit](../README.md).

> An LLM bracketed by two deterministic guards: an ingestion pattern for
> LLM-curated knowledge bases.

A model that curates a knowledge base will eventually write something wrong,
leaky, or both. In this pipeline the model only ever PROPOSES typed,
provenance-carrying links through a validated CLI into a staging area, and a
zero-LLM verifier re-checks every proposal (grammar, provenance, an injected
policy gate, an injected scrubber) before anything reaches the append-only
registry that is the source of truth. The shape comes out of a real
community-KB system, where each phase was validated with live end-to-end
runs on a certifier instance (it ships default-off there; it has not yet run
in continuous production, and this kit does not claim otherwise).

## What is in the box

- `SKILL.md` / `AGENTS.md`: the skill entrypoints (Claude Code frontmatter
  and generic-agent mirror; same body).
- `scripts/wiki-links.py`, `scripts/wiki-novelty.py`,
  `scripts/wiki-verify.py`: the three generic stages. Stdlib-only Python,
  deterministic, no daemon, no network.
- `scripts/wiki-pipeline.py`: the entry point that runs the three in order
  from one host-owned config file. It adds no capability to the engine.
- `scripts/tests/`: the hermetic suite, kept in the development repository
  (not shipped with this engine).
- `references/`: the pipeline contract, the linker prompt template, and the
  OpenClaw integration notes.

## Quick start

Two files in your knowledge tree, then one command. The commands below run
from that tree, so they name the kit explicitly: nothing here assumes the
engine and the material live in the same place, because they do not.

```bash
KIT=/where/you/cloned/this-kit              # the engine
cd /your/knowledge/tree                     # the material

# 1. Declare your vocabulary
cat > wiki-ingest.json <<'EOF'
{"subject_kind": "member",
 "object_kinds": ["session", "theme", "skill"],
 "edge_types": ["interested-in", "spoke-at", "offers-skill"]}
EOF

# 2. Declare how a pass runs here. The policy gate and the scrubber are
#    YOURS: running without one is allowed, but it has to be said out loud.
#    Paths AND commands resolve against this file's directory, because the
#    pass runs from there whatever directory you launch it from.
cat > wiki-pipeline.json <<'EOF'
{"globs": ["member-profile/*.md"],
 "store": "audits/links.jsonl",
 "state_dir": "state",
 "policy_cmd": "./my-policy-gate",
 "scrub_cmd": "./my-scrubber",
 "linker_cmd": "claude -p --allowedTools 'Read,Grep,Glob,Bash'"}
EOF

# 3. One pass: novelty -> your linker -> verify and promote
python3 "$KIT/ingestion/scripts/wiki-pipeline.py" --config wiki-pipeline.json run
```

The runner prints what each stage did, including how many edges each of the
four gates dropped: on a pass over real material that number is the one worth
reading, because it says whether the gates are looking at anything.

With a person as the linker, the same pass is three commands and the two ends
are unchanged:

```bash
python3 "$KIT/ingestion/scripts/wiki-pipeline.py" --config wiki-pipeline.json novelty
python3 "$KIT/ingestion/scripts/wiki-pipeline.py" --config wiki-pipeline.json directive
# ... stage edges with wiki-links.py, exactly as the rendered directive says:
#     it carries the full command, interpreter and path included ...
python3 "$KIT/ingestion/scripts/wiki-pipeline.py" --config wiki-pipeline.json promote
```

The three stages are still usable on their own (`scripts/README.md` documents
their flags); the runner is a gesture over them, not a layer in front.

The hermetic suite (`python3 -m unittest discover -s scripts/tests -t
scripts/tests`) lives in the development repository and does not ship with
this engine.

## What this is NOT

- Not a search index or a projection engine: how promoted edges become
  discoverable is your adapter (the references describe the origin's).
- Not a consent system: the policy hook exists precisely because that logic
  must re-read YOUR source of truth.
- Not affiliated with any vendor.

## Provenance

Extracted from the rene-agent template (FEAT-051 pollination v2), where the
boundary between the portable core and the product shell is documented in
`design/interlink-pollination-portability.md`. The origin repo is a
public-candidate and may not be publicly reachable yet; no link is given so
none can rot.

