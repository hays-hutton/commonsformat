# Commons Format Resolver

The resolver spec module. Defines what a Commons Format resolver does
and the conformance contract any resolver implementation must
satisfy.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
  and `commonsformat-parser`
- `commonsformat.md` — the resolver's contract
- `evals.toml` — interface-level conformance cases
- `LICENSE` — MPL-2.0

This module ships no executable code. Consumers generate resolver
implementations from this module's prose and verify them against
the merged eval suite.

## Bootstrapping

The resolver is the third foundational tool. With the format-spec
module, the parser, the eval runner, and the resolver, a consumer
has everything needed to verify Commons Format modules locally. Adding
the fetcher (separate module) extends this to network-fetched
dependencies.

## Runnability

This module's eval suite contains no `fixture://` references;
all input is inline within the eval cases. The resolver tests
synthetic dependency graphs encoded directly in case `input`
tables. There is no `fixtures/` directory and none is required
to run the suite — the runner can drive these cases with
nothing but the resolver implementation in hand.
