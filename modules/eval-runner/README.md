# Commons Format Eval Runner

The eval runner spec module. Defines what a Commons Format eval runner
does and the conformance contract any runner implementation must
satisfy.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
  and `commonsformat-parser`
- `commonsformat.md` — the runner's contract
- `evals.toml` — interface-level conformance cases
- `LICENSE` — MPL-2.0

This module ships no executable code. Consumers generate runner
implementations from this module's prose and verify them against
the merged eval suite.
