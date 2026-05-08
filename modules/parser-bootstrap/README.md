# Commons Format Parser (Bootstrap)

The bootstrap parser spec module. The seed crystal of the
self-hosting toolchain.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
- `commonsformat.md` — the bootstrap parser's narrow contract
- `evals.toml` — minimal D0 eval suite verifying the parser can
  read the bootstrap-relevant modules
- `LICENSE` — MPL-2.0

## What this is for

This module describes a deliberately minimal parser that exists for
one job: read enough of the Commons Format format to load the production
parser, runner, and resolver spec modules so they can be generated.

It is the **only** module that gets hand-shepherded into existence.
A consumer reads the format-spec prose with eyes, generates a
bootstrap parser by prompting a code generator, iterates against
this module's small eval suite, and uses the result to bootstrap
the rest.

The bootstrap parser is **D0 only**. It is not for production use.
Once the production parser is bootstrapped, this module retires.

## Bootstrap procedure

See `commonsformat.md` §"Bootstrap procedure" for the full sequence.

## Runnability

This module's eval suite is **not separately runnable**. The cases
reference fixtures (`fixture://commonsformat-format`,
`fixture://commonsformat-parser`, etc.) that point at canonical
sibling modules and one synthetic negative-case fixture. These
fixtures are not committed here by design: doing so would duplicate
canonical sibling content into the same release.

The fixture-prep step lives in the bootstrap procedure itself, in
`commonsformat-bootstrap/commonsformat.md` §"Stage 1.0". Anyone running
this module's evals must execute that prep step first (copy the four
sibling modules into `fixtures/`, construct the synthetic fixture).
Outside of a bootstrap context, this module is read-only.
