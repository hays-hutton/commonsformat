# Commons Format Format

This is the format-spec module for Commons Format. It is itself a Commons Format
module, demonstrating the format's philosophy by being a clean instance
of it.

## What's here

- `commonsformat.toml` — module metadata
- `commonsformat.md` — the canonical specification
- `evals.toml` — the conformance suite that any implementation must pass
- `LICENSE` — MPL-2.0

This module ships no executable code. The format's correctness is
demonstrated by its eval suite, not by reference implementations.

## Bootstrapping

If you are encountering Commons Format for the first time and want to build
working tooling:

1. Read `commonsformat.md`. It specifies the format completely.
2. Use a code generator of your choice to produce a parser, resolver,
   and eval runner in your target language. The spec is sufficient
   context.
3. Use your generated parser to read `evals.toml`.
4. Compile the eval cases into your language's test framework and run
   them against your generated tooling.
5. If conformance passes, you have a working Commons Format implementation.

The format does not ship reference parsers because shared bytes are
exactly what the format is designed to avoid. Your generated tooling
will be different from anyone else's, by design.

## Status

Version 0.1, draft. Breaking changes expected before 1.0.
