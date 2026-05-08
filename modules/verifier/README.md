# Commons Format Verifier

The verifier spec module. Defines deployment-tier verification for
Commons Format implementations.

## What's here

- `commonsformat.toml` — module metadata, depends on `commonsformat-format`
- `commonsformat.md` — the verifier's contract
- `evals.toml` — tier-enforcement conformance cases
- `LICENSE` — MPL-2.0

The verifier is the policy gate. It composes the outputs of the
parser, eval runner, fetcher, and lockfile tool, and decides
whether the consumer's declared deployment tier is met. Tier
requirements come from format-spec §11; the verifier enforces
them.

This is the most security-critical tool in the chain. Multi-
generator conformance applied to the verifier itself is
particularly valuable — multiple independently-generated verifiers
all reaching the same verification result is meaningfully more
trustworthy than a single one's word.
