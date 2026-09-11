# Integrating the pipeline into an OpenClaw host

How the origin system wires the kit's three stages into a live OpenClaw
instance, generalized. Everything here is host wiring: the kit works the same
under any scheduler.

## The origin wiring, as a reference shape

- **Cadence**: two cron jobs. A frequent zero-LLM command job (every 15
  minutes in the origin) runs the PROJECTION, which is the discovery
  adapter, not part of this kit; a daily silent LLM job on the coordinating
  (unsandboxed) agent runs novelty, then the linker directive, then the
  verifier. Both jobs are SILENT: their output is delivered nowhere unless a
  step errors.

  **Do not copy that second job as three steps the agent runs.** It is the
  origin's shape, and it is the shape this kit moved away from: an agent that
  runs the verifier holds the verify command line, `--policy-cmd`,
  `--scrub-cmd` and their opt-outs included. Give the cron job
  `wiki-pipeline.py run` instead, with the agent bound as `linker_cmd`: the
  turn then stages and nothing else, and the two ends stay with the host.
  Nothing about the cadence changes.
- **Stores**: the live registry lives in a committed, snapshot-backed
  directory (the origin: `audits/`, included in the instance's git
  snapshot), because it is the SOURCE OF TRUTH for the links and must
  survive a rebuild. Staging and the novelty snapshot/bundle live in runtime
  state (the origin: `state/`, gitignored): they are scratch by contract.
  Put the truth where your backups are; put scratch where they are not.
- **Policy gate**: the origin's `--policy-cmd` equivalent re-reads its
  consent ledger and answers "is this subject's own ledgered sharing
  decision an accept?". The gate re-reads the ledger on every verify pass;
  nothing is cached, so a revocation converges on the next pass.
- **Scrub hook**: the origin's scrubber strips handles, emails, links and
  phone-shaped runs; anything attributable that survives scrubbing drops the
  edge. The same scrubber runs AGAIN at projection time: the verifier is the
  earlier of two nets, not the only one.
- **Discovery adapter**: the origin projects strong edges (weight after
  recency decay above a threshold) to ONE flat markdown page directly under
  a shared directory that every agent's embedding index covers. Each
  projected line carries a provenance marker comment above it, so a
  revocation prune can grep its way to every trace of a subject.

## Non-recursive index scopes (the gotcha that shapes discovery)

OpenClaw `memorySearch.extraPaths` index the files DIRECTLY under a listed
directory; they do NOT recurse into subdirectories. Two consequences for a
discovery adapter:

1. Project to a page that sits DIRECTLY under an already-indexed directory,
   and no per-agent configuration needs to change when the page appears.
2. If instead you mount a whole tree, every subdirectory whose files must be
   retrievable needs its own entry in the index scope, and new content needs
   a pivot row in the indexed INDEX file or broad queries will rank overview
   files above it.

## Two hard-won agent-configuration rules (any OpenClaw host)

If your wiring CREATES or CONFIGURES agents (the linker's agent, a
coordinating agent), two rules the origin system paid real incidents to
learn:

1. **`sandbox` and `tools.deny` count ONLY inside the agent's own
   `agents.list[]` entry.** Setting them in `agents.defaults` is inert for
   those keys: an agent served without its own entry runs with the FULL
   profile, including `exec` on the host (origin incident TECH-078; upstream
   issue openclaw/openclaw#107661). Verify per agent, never per defaults.
2. **A per-agent `memorySearch` block must be COMPLETE.** The cron/isolated
   execution path does not merge `agents.defaults` into a partial per-agent
   block: an agent whose entry carries `memorySearch` without its provider
   ran BLIND on every cron turn in the origin system until fixed
   (TECH-077). Any surface that writes a member/agent `memorySearch` or
   `tools.deny` block must write the whole block and heal existing partial
   ones at deploy time.

## Cron-area activation (if your host gates cron changes)

The origin's cron applier refuses to ADD jobs into a cron area that has no
live job unless the operator names the area explicitly (an activation, not a
reconcile). If your host has an equivalent interlock, remember the first
deploy of this pipeline is an ACTIVATION of its area.
