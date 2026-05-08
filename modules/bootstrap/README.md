# Commons Format Bootstrap

The end-to-end bootstrap process for Commons Format. The one document a
person encountering Commons Format for the first time needs to read.

## What's here

- `commonsformat.toml` — module metadata, depends on every other Open
  Spec tooling module
- `commonsformat.md` — the bootstrap procedure, including a generic
  prompt suitable for any generator CLI
- `evals.toml` — eval suite that verifies the END STATE of a
  successful bootstrap (does the consumer have a working D1
  toolchain?)
- `LICENSE` — MPL-2.0

## How to use this

If you have:
- A Git clone of all the Commons Format modules
- Access to a capable code generator (Claude, GPT, etc.) via CLI
- A target language toolchain on your machine

...then the procedure in `commonsformat.md` walks you from no
installation to a working D1 Commons Format toolchain. The procedure
takes 15-60 minutes depending on generator speed.

The procedure is described as prose plus a generic CLI prompt.
Different consumers may use different CLIs, different generators,
different target languages. The eval suite verifies the end state
regardless.

## What you get

After bootstrap, you have:
- A parser, eval runner, resolver, fetcher, lockfile tool,
  generator orchestrator, and verifier — all generated in your target
  language by your chosen generator
- A lockfile recording the bootstrap state
- D1 conformance verified by your new verifier
