# The pipeline contract

The three stages, their exact obligations, and the injection points. This is
the normative document; the scripts implement it.

`wiki-pipeline.py` runs the three in order from one host-owned config and is
NOT a fourth stage: it holds no rule of its own, calls the same functions the
three scripts call, and can be bypassed by invoking them directly. Where it
does make a normative choice — the model stages, the runner promotes — the
choice is stated in Stage 2 below, not left in the code.

## Stage 1: novelty (`wiki-novelty.py`)

Deterministic, zero-LLM, in front of the linker.

- A **source unit** is a file under `--root` matching a `--glob` pattern. The
  host defines unit-hood by choosing the globs; the kit does not know what a
  unit means.
- Each pass hashes every unit (sha256 of content) and diffs against the
  previous snapshot (`--snapshot`, JSON `{version, generated_at, hashes}`).
  New or changed hash = novel. First pass (no snapshot, unreadable snapshot,
  or future version) = everything novel: initial population is the point.
- Output: the **bundle** (`--bundle`, JSON `{version, generated_at, units:
  [{unit, content}]}`), carrying the novel units' raw content for the linker
  to read. Sorted, deterministic.
- The snapshot advances when the pass completes, atomically (tmp + rename).
- The pass's own outputs (snapshot, bundle, their tmp twins) are never
  source units, so a root-covering glob cannot feed the pass its own
  product. Absolute glob patterns and patterns matching outside `--root`
  are refused loudly (exit 2): misconfiguration stays visible.
- **Eligibility gates before the model too.** The origin enumerates
  CONSENTING units only at this stage, so non-eligible content never even
  reaches the linker. The generic equivalent is `--filter-cmd` (unit
  relative path on stdin, exit 0 includes, any failure excludes,
  fail-closed). The verify-side policy gate stops PROMOTION; only this
  stage stops EXPOSURE.

Crash semantics: a consumer (linker) that dies after the pass loses that
round's novelty; the unit's next change re-triggers it. This is deliberate:
the pipeline is a best-effort enrichment loop, and the alternative (a cursor
the consumer must ack) buys exactly-once at the price of a stuck queue when
the consumer wedges. Do not add an ack protocol; re-trigger on change.

Concurrency: single writer assumed. The origin serializes passes under a cron
flock; your host owns cadence and mutual exclusion.

That assumption was measured on 2026-08-05, and it is not free. Two things
fail when it is broken, and they fail differently. The method is below both
figures; neither is in the hermetic suite, because one of them is a race and
the other would be a test asserting a defect.

`atomic_write` builds its temporary name by appending `.tmp` to the output
path, so concurrent passes over the same state contend for ONE file: an
unreadable snapshot then reads as "no previous pass" and the whole corpus
silently re-enters as novel. Reproduced ONCE in 42 rounds — real, rare, not
deterministic. Method: wipe the state dir, launch eight `novelty` passes at
once over the same state with DIFFERENT globs (same glob makes every pass
compute the same bytes, so an interleave is invisible and the bench measures
itself), wait, then `json.loads` the snapshot and the bundle and look for
leftover `.tmp` files.

Concurrent PROMOTION fails deterministically and more loudly: four `promote`
runs launched together on 20 staged edges had two of them read staging before
either cleared it, so 40 records landed for 20 edges and each of the two
reported `promoted=20`. The fold still shows 20 edges — the registry is not
wrong — but the count an operator reads is, and the injected hooks ran twice
on every record. Method: stage 20 distinct edges, launch four promotions in
parallel, count lines in the store against distinct folded edges.

Privacy note: the bundle carries RAW unit content and belongs in host-side
scratch storage, never in a tree other agents index. Scrubbing happens
downstream (verifier gates, and whatever renders promoted edges), not here.

## Stage 2: the linker (an LLM turn; not a script)

The ONLY stage with a model in it, and the ONLY write path it gets is:

    wiki-links.py --manifest ... --store ... --staging ... stage \
      --from <subject_kind>:<key> --to <kind>:<slug> --type <edge-type> \
      [--label-from ...] [--label-to ...] [--weight ...]

- The linker reads the bundle, decides which typed edges the novel content
  supports, and STAGES them. It never writes the live store, never edits the
  staging file by hand, never invents JSON.
- Prompt rules tuned against real model behavior in the origin's E2E runs
  are in [`linker-directive.md`](linker-directive.md). The two that matter
  most:
  connect ONLY what the source states (never infer or invent), and labels are
  display sugar that must never carry a phone, handle, email or URL.
- Drops at the verifier are EXPECTED, not an error the linker should route
  around. A linker that starts pre-checking policy is a linker that starts
  believing it knows policy; it does not. Stage and let the verifier decide.
- **The linker does not promote.** Under `wiki-pipeline.py` the runner calls
  the verifier after the turn, so the model never holds the verify command
  line — which carries `--policy-cmd`, `--scrub-cmd` and their explicit
  opt-outs. Handing a model flags it could adjust to be helpful converts the
  host's explicit decision into the model's; a host that wires the stages by
  hand and wants the model to run the verifier is choosing that, and
  `{PROMOTION_NOTE}` in the directive template is where it says so.
- **Two things are dropped where no counter is looking, one on each side of
  staging.** Before it: `wiki-links.py stage` exits 2 on a bad slug, an
  undeclared type or an over-long label, so that proposal never reaches
  staging and never reaches a counter — it is refused inside the model's
  turn. After it: `run_verify` reads staging through the fold, and the fold
  SKIPS any row whose nodes or type fail the manifest (see "Fold semantics"
  below). Those rows do not reach the grammar gate either; they are not
  counted as dropped and they are not in `staged`.

  Measured on a hand-written staging of five records, one per case:
  `staged=3 promoted=1 dropped-grammar=1 dropped-provenance=1`. The two rows
  with a bad type and a bad slug are simply gone — the total says three where
  the file has five. `dropped-grammar` counted the over-long LABEL, which is
  the only branch of that gate `run_verify` can still reach; `provenance`
  fired as documented, on the row staged without a subject key.

  So on a compliant pass the two built-in gates fire ZERO times by
  construction — both re-check what the CLI already enforced — and the only
  gates that can drop anything are the two the host injects. Reading that
  zero as "the model behaved" is reading the wrong number twice over: what
  the model got wrong is refused upstream, and what a drifted manifest
  invalidates disappears downstream.

## Stage 3: verifier (`wiki-verify.py`)

Deterministic, zero-LLM, behind the linker. Re-checks every staged record
against the rules the model was asked to follow but is never trusted to have
followed. Four gates, in order:

| Gate | Check | Source of truth |
|------|-------|-----------------|
| grammar | `from` a subject node, `to` a declared object node, `type` declared, labels re-normalized (collapse + length cap) | the manifest, re-parsed |
| provenance | `subject_key` present and equal to the `from` node's key; staging is folded WITHOUT the legacy repair, so a missing key is a drop, not a heal | the record itself |
| policy | `--policy-cmd` exits 0 for the record (JSON on stdin) | the HOST's store, re-read inside the command |
| scrub | `--scrub-cmd` receives `{"label_from": ..., "label_to": ...}` JSON on stdin and answers the same JSON shape scrubbed on stdout, exit 0 | the host's scrubber |

- A record failing any gate is dropped with a per-reason counter; survivors
  are appended to the live store through the ONE shared record shape
  (`wiki_links.assert_record`), so staging, direct asserts and promotion can
  never drift into different shapes.
- Hooks fail CLOSED: a hook that times out (`--hook-timeout`, default 60s),
  crashes, or answers with something unparseable drops the edge (counted as
  `hook-error`); a broken gate is never an open gate.
- Running without hooks is an explicit decision: the verifier refuses to
  start unless each absent hook is opted out (`--allow-no-policy`,
  `--allow-no-scrub`).
- Staging is then cleared: it is scratch, re-created on the next linker pass.
  A re-run on cleared staging is a no-op.
- `--dry-run` reports what would promote and touches nothing.

## The record shape

```json
{"op": "assert", "id": "<from>\t<type>\t<to>", "ts": "<iso-utc>",
 "from": "member:alice", "to": "theme:rag", "type": "interested-in",
 "subject_key": "alice", "label_from": null, "label_to": "RAG",
 "weight": 1.0}
```

Fold semantics (`wiki-links.py list`): last op per edge (`from + type + to`)
wins; the first assert stamps `created`, the latest stamps `last_seen`; a
`retire` hides the edge, a later assert revives it with its original
`created`. Malformed, unknown-op or grammar-invalid lines are skipped.

## The manifest (`wiki-ingest.json`)

```json
{
  "version": 1,
  "subject_kind": "member",
  "subject_key_pattern": "^[a-z][a-z0-9-]{1,63}$",
  "object_kinds": ["session", "theme", "skill"],
  "edge_types": ["interested-in", "spoke-at", "attended", "asked-about",
                  "offers-skill", "feedback-on"]
}
```

Every field optional (these are the defaults); unknown fields are refused so
drift stays visible. The defaults mirror the origin's vocabulary, with one
structural difference stated honestly: the origin has NO manifest (its
vocabulary is hardcoded in `kb-links.py` and its member keys are validated
by a dedicated module whose grammar is `^(tg|wa)-([0-9]+)$`); the manifest
IS the extraction seam. An origin-shaped host would inject
`"subject_key_pattern": "^(tg|wa)-[0-9]+$"` to match its channel-qualified
keys.

## What the kit deliberately does NOT contain

- **A discovery adapter.** How a promoted edge becomes searchable (a
  projected page, a database, a search index) is the host's. The origin
  projects strong edges to a flat page under a directory every agent's
  embedding index covers; see
  [`integration-openclaw.md`](integration-openclaw.md).
- **A decay/weighting policy.** The origin applies a recency half-life at
  projection time, not in the registry. Weights are stored; interpretation is
  the reader's.
- **A consent system.** The policy gate is a hook precisely because consent,
  moderation and allowlisting are host semantics. The hook receives the whole
  record and must re-read the host's own source of truth.
- **Locks and schedules.** Cadence, mutual exclusion and retry are host
  wiring. `wiki-pipeline.py` runs ONE pass when something invokes it; what
  invokes it, how often, and what stops two of them overlapping is yours.
