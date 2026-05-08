# Commons Format Fetcher

The fetcher spec module. Defines what a Commons Format fetcher does and
the conformance contract any fetcher implementation must satisfy.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
- `commonsformat.md` — the fetcher's contract
- `evals.toml` — interface-level conformance cases using mock Git
  endpoints
- `LICENSE` — MPL-2.0

The fetcher is the boundary between the local toolchain and remote
repositories. It converts spec URLs into module content, then
returns to local processing. It does not parse, resolve, or merge —
those are downstream concerns.

## Runnability

This module's eval suite references ten synthetic fixtures
(`fixture://repo/jane/specs/rate-limiting@<ref>`,
`fixture://nonexistent-repo@v1.0.0`, etc.) that are not committed
here. The fixtures are authored as part of Stage 4.0 of the
bootstrap procedure
(`commonsformat-bootstrap/commonsformat.md` §"Stage 4.0"); they
are bootstrap-time test data, not module content. A `fixtures/`
directory is populated at bootstrap time and gitignored.

Outside of a bootstrap context, this module's eval suite is not
separately runnable.
