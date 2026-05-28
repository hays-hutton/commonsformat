# Commons Format Lockfile

The lockfile spec module. Defines lockfile generation and
verification for Commons Format dependency trees.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
- `commonsformat.md` — the lockfile tool's contract
- `evals.toml` — interface-level conformance cases
- `LICENSE` — MPL-2.0

The lockfile records a dependency tree's resolved state and
detects divergence on subsequent runs. The lockfile structure
itself is specified by format §14; this module specifies the
operations that produce and verify lockfiles.

## Runnability

This module's eval suite references four synthetic fixtures
(`fixture://single-dep`, `fixture://three-deps`,
`fixture://module-content-A`, `fixture://lockfile-A`,
`fixture://state-matches-A`) that are not committed here. The
fixtures are authored as part of Stage 4.0 of the bootstrap
procedure (`commonsformat-bootstrap/commonsformat.md`
§"Stage 4.0"); they are bootstrap-time test data, not module
content. A `fixtures/` directory is populated at bootstrap
time and gitignored.

Outside of a bootstrap context, this module's eval suite is
not separately runnable.
