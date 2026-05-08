# Commons Format Orchestrator

The orchestrator spec module. Owns the generation-verification loop
for Commons Format implementations.

## What's here

- `commonsformat.toml` — module metadata; depends on commonsformat-format and
  commonsformat-eval-runner
- `commonsformat.md` — the orchestrator's contract, including the
  iteration loop semantics
- `evals.toml` — interface and functional cases using mock
  generators
- `LICENSE` — MPL-2.0

## What's new in v0.1.2

This module was named `commonsformat-generator-harness` in v0.1.0 and
v0.1.1. It is renamed `commonsformat-orchestrator` in v0.1.2 because
the old name described only one step (single-shot generation) of
what the workflow actually requires.

The expanded contract owns the iteration loop: generate → run
evals → diff failures → refine prompt → regenerate, until
conformance is achieved or the configured budget is exhausted.
This closes a gap identified during the v0.1.1 audit where the
bootstrap procedure described a loop that no module owned.

Multi-generator conformance is achieved by invoking the
orchestrator multiple times with different generator
configurations, not by combining generators within a single
invocation. The orchestrator's contract is about one generator's
iteration loop; multi-generator coordination happens at a higher
layer (typically the consumer's bootstrap procedure or CI pipeline).
