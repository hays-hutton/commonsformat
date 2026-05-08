# Commons Format Parser

The parser spec module. Describes what a Commons Format parser does and
defines the conformance contract any parser implementation must
satisfy.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
- `commonsformat.md` — the parser's contract
- `evals.toml` — interface-level conformance cases
- `LICENSE` — MPL-2.0

This module ships no executable code. Consumers generate parser
implementations from this module's prose and verify them against the
merged eval suite (this module's evals plus the format-spec module's
evals via the dependency).

## Runnability

This module's eval suite references nine synthetic fixtures
(`fixture://valid-minimal`, `fixture://malformed-toml`, etc.)
that are not committed here. The fixtures are authored as part of
Stage 2.0 of the bootstrap procedure
(`commonsformat-bootstrap/commonsformat.md` §"Stage 2.0"); they
are bootstrap-time test data, not module content. A `fixtures/`
directory is populated at bootstrap time and gitignored.

Outside of a bootstrap context, this module's eval suite is not
separately runnable.
