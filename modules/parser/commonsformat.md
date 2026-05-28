# Commons Format Parser

A parser for Commons Format modules.

## Premise

The parser reads a module directory from disk and produces a structured
representation of the module's contents. The structured representation
contains the parsed metadata, the parsed prose with extracted tagged
sections, and (if present) the parsed eval suite.

The parser does not resolve dependencies, does not fetch from Git, does
not verify lockfiles, and does not run evals. Those are separate
concerns handled by separate tools, each specified by its own module.

This module describes what a conformant parser must do. It does not
prescribe how a parser is implemented, what language it is written in,
what its calling conventions are, or how it reports errors. Those are
decisions consumers make when generating their parser.

## Interface

<intent>
A parser is a function or component that takes a path to a module
directory on disk and returns a Module structure containing:

- The parsed metadata from `commonsformat.toml`
- The parsed prose from `commonsformat.md`, with tagged sections extracted
- The parsed eval suite from `evals.toml` if present
- The parsed metadata from any auxiliary files referenced from
  `commonsformat.toml`

If the module directory does not contain a valid Commons Format module per
the format specification, the parser reports the violation and does
not return a Module structure. The format of the violation report is
the consumer's choice; the violations themselves are determined by
the format.

Typed signature (using this module's `schema.sql` vocabulary):

```
parse_module(path: TEXT) -> modules | [parse_violations]
```

A successful return populates `modules` plus the contributing rows
across `module_authors`, `module_dependencies`, `tagged_sections`,
`named_constraints`, `module_examples`, `eval_cases`,
`eval_case_verifies`, `eval_properties`, `schema_tables`, and
`schema_columns`. A failed return populates `parse_violations`
rows.

The schema is the canonical declaration of the parsed-module shape
specified informally in format-spec §10. Other tools consuming a
parsed module (resolver, eval-runner, verifier, lockfile tool) may
mirror these shapes in their own schemas or accept the parser's
output values directly, depending on language choices.
</intent>

## What the parser must accept

<constraints>
- accepts-conformant-modules: any module directory that conforms to
  the format specification produces a Module structure containing all
  fields the format defines
- preserves-tagged-content: tagged section content is extracted
  verbatim, preserving whitespace and Markdown formatting inside the
  tags
- preserves-prose: prose outside tagged sections is preserved as
  parsed Markdown structure (or as raw text; both are conformant)
- handles-utf8: input files in UTF-8 are accepted; non-UTF-8 input
  is rejected with an encoding violation
- handles-line-endings: LF and CRLF line endings are both accepted;
  internal representation normalizes to LF
- deterministic: parsing the same module twice produces equivalent
  Module structures
- offline: parsing does not require network access
</constraints>

## What the parser must reject

<constraints>
- rejects-missing-required-files: a directory without `commonsformat.toml`,
  `commonsformat.md`, or `LICENSE` is rejected
- rejects-malformed-toml: TOML files violating the format's TOML
  subset are rejected
- rejects-malformed-markdown: Markdown files violating the format's
  Markdown subset are rejected (where the subset is restrictive; the
  parser need not reject CommonMark constructs the subset permits to
  be ignored)
- rejects-malformed-frontmatter: missing required fields or invalid
  field values in `commonsformat.toml` are rejected
- rejects-malformed-tags: tagged sections that are unclosed,
  improperly nested, or violate uniqueness rules are rejected
- rejects-non-utf8: files containing non-UTF-8 bytes are rejected
</constraints>

## Anti-patterns

<avoid>
- Performing dependency resolution. The parser handles a single
  module in isolation.
- Fetching from network. The parser operates on local filesystem
  only.
- Executing eval cases. The parser parses the eval suite into a
  structured representation; running cases is the eval runner's job.
- Auto-correcting malformed input. If the input violates the format,
  the parser rejects it. It does not silently fix things.
- Tolerating non-subset TOML or Markdown features. The parser
  enforces the subsets defined in the format spec.
</avoid>

## Module structure produced

The Module structure produced by the parser contains the logical
contents specified in format-spec §10 (Logical Module Structure):
metadata, prose with extracted tagged sections, constraints,
interface, avoid, threat_model, examples, evals (when verifies is
declared), and path.

Concrete representation is at the implementation's discretion. Two
conformant parsers may use different in-memory data structures or
field names; what matters is that the logical contents specified by
the format are accessible.

## Threat model

<threat-model>
The parser operates on potentially adversarial input. A malicious
module on disk should not cause the parser to:

- Crash unexpectedly (controlled rejection is fine; uncontrolled
  failure is not)
- Consume unbounded memory or time (parser must have resource bounds)
- Execute arbitrary code (parser does not interpret content as code)
- Access network or filesystem outside the module directory
- Leak information through timing channels in security-relevant
  comparisons (e.g., when checking checksums or signatures, though
  those are not the parser's primary responsibility)

The parser is the first line of defense against malformed or hostile
modules. Subsequent tools (resolver, eval runner) trust that the
parser has validated the input's structural correctness.
</threat-model>

## Verification

This module's eval suite (`evals.toml`) defines what conformance
means for a parser implementation. A parser passes conformance by
passing all cases in the merged eval suite (this module's evals plus
the eval cases inherited from the format-spec module via the
dependency).

The format-spec module already contains extensive parsing-related
eval cases (TOML subset acceptance and rejection, Markdown subset
parsing, tagged section extraction, module loading, encoding
handling). This module's evals add interface-level cases that test
the parser as a callable component, separately from the format
content it processes.

Consumers generating a parser implementation iterate against the
merged eval suite until conformance is achieved. The first
generation rarely passes everything; the iteration is normal and
expected.
