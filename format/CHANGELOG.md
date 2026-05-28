# Changelog

## 0.2.1 — 2026-05-28

Eval suite expansion to verify the new §8 schema constraints, plus
a coordinated retrofit of seven canonical modules so v0.2 ships
with worked examples rather than aspirational prose. Format-spec
content (§1–§18) is unchanged from 0.2.0; this is an evals-only
patch release of the format-spec module.

**Eleven new cases in `evals.toml`** under the existing
`[[cases]]` array, verifying `schema-optional`,
`schema-subset-strict` (four cases: positive, CREATE VIEW
rejection, vendor type rejection, IF NOT EXISTS rejection),
`schema-header-comment` (two: present, missing-warns),
`schema-no-cross-module-fk` (two: within-module FK, external FK
rejected), `schema-non-merge`, and `schema-interface-vocabulary`.
Fixtures referenced by these cases (`module-no-schema`,
`module-with-schema-and-dep-with-schema`, etc.) are follow-up;
runners that don't yet have the fixtures will report the cases as
skipped per §9.3.

**Coordinated retrofit (separate module releases).** Seven
canonical modules now ship a `schema.sql` and an updated
`<interface>` section using their own schema's vocabulary:

- `commonsformat-parser` 0.1.1 → 0.1.2 (canonical parsed-module shape)
- `commonsformat-parser-bootstrap` 0.1.0 → 0.1.1 (subset of parser's shape)
- `commonsformat-lockfile` 0.1.0 → 0.1.1 (lockfile content as relational shape)
- `commonsformat-resolver` 0.1.2 → 0.1.3 (dependency graph, merged spec)
- `commonsformat-eval-runner` 0.1.1 → 0.1.2 (run results)
- `commonsformat-fetcher` 0.1.1 → 0.1.2 (fetch results + optional cache)
- `commonsformat-verifier` 0.1.1 → 0.1.2 (decision + evidence shapes)

Each retrofitted module's typed interface signature uses table
names from its own `schema.sql` for the things it produces, and
DDL primitive types for arguments and other return shapes. Schemas
do not cross module boundaries (§8.3); modules consuming
parsed-module values mirror the relevant shape locally rather than
reaching into a dependency's schema.

The `commonsformat-orchestrator` and `commonsformat-bootstrap` modules
were not retrofitted: the orchestrator's runtime state is
transient and doesn't have a natural relational shape, and
bootstrap is a procedural orchestration spec with no shaped data.

## 0.2.0 — 2026-05-28

Format version bumps from 0.1 to 0.2. Backward-compatible addition:
the optional `schema.sql` file. Modules declaring `commonsformat =
"0.1"` remain conformant under a 0.2 implementation; they simply
ship no schema.

**New §8: Data Shape: `schema.sql`.** A module may optionally
declare the shape of data it produces, consumes, or reasons about
as pinned-SQLite-subset DDL. The DDL is a shape commitment, not a
storage commitment — a `CREATE TABLE` does not imply the module
uses a database at runtime. Runtime representation is the
generator's choice. The intuition is Brooks': giving the generator
a precise relational vocabulary tightens generation more than
prose alone can.

**Pinned subset (§8.1).** Statements `CREATE TABLE`, `CREATE
INDEX`. Types `INTEGER`, `REAL`, `TEXT`, `BLOB`, `TIMESTAMP`,
`BOOLEAN`. Constraints `PRIMARY KEY`, `FOREIGN KEY` (within-module
only), `NOT NULL`, `UNIQUE`, `CHECK`, column defaults. Single-line
`--` comments. Anything else is rejected.

**Required header comment (§8.2).** Each `schema.sql` begins with
a disclaimer that the DDL is shape, not storage. The text exists
as a defense against the file-shape prior that pushes generators
toward database-backed runtimes.

**Schemas do not merge (§8.3).** Each module owns its tables.
`FOREIGN KEY` must reference a table in the same file; cross-module
foreign keys are rejected. Cross-module relationships are expressed
behaviorally (in `<constraints>` prose, in eval cases) rather than
structurally. Database-per-service discipline, applied to specs.

**Interface vocabulary reuse (§8.4).** When `schema.sql` is
present, the `<interface>` section may reference DDL types and
table names from the same module directly (e.g., `status(key: TEXT)
-> buckets`).

**Structural constraints migrate into DDL (§8.5).** Items
expressible as `NOT NULL`/`UNIQUE`/`CHECK`/`FOREIGN
KEY`/`PRIMARY KEY` belong in `schema.sql`. The `<constraints>`
tagged section retains things DDL cannot express: rate-of-change
rules, multi-row invariants, fairness, timing, ordering.

**Logical schema (§8.6).** A parsed module that shipped
`schema.sql` adds a logical `schema` entry to its parsed contents,
alongside metadata, prose, evals, etc.

**Generator framing (§8.7).** Three converging mitigations defend
against the storage-prior leak: the in-file header comment, this
format-spec section, and a corresponding update to
`commonsformat-orchestrator`'s standard prompt. Empirical
validation was run during the design pass (three Claude
general-purpose agents producing Python implementations of parser,
lockfile, and resolver specs each handed a `schema.sql` — all
three produced in-memory dataclasses with zero database imports
across 1,584 lines).

**Section renumbering.** Inserting §8 shifted subsequent sections
by one: old §8 → §9, old §9 → §10, …, old §17 → §18. Cross-module
references that named a section by number have been updated to
match. Modules that referenced sections by name (e.g., "the merge
algorithm") were unaffected.

**Six new conformance constraints (§15.1):** `schema-optional`,
`schema-subset-strict`, `schema-header-comment`,
`schema-no-cross-module-fk`, `schema-non-merge`,
`schema-interface-vocabulary`. Eval cases verifying these
constraints are a follow-up; the constraints land as warnings
until cases are written, per §9.7.

**Rejected alternatives.** JSON Schema (weaker generative power
than DDL once interface signatures reuse the same vocabulary;
revisit only if a real module surfaces a case DDL can't carry).
TypeScript type literals (declaring TS as the lingua franca is a
statement; per-language compilation overhead). A CF-native DSL
(less generator training signal; format becomes a type-system
designer). `CREATE SHAPE` keyword (kills the storage prior harder
but breaks `sqlite3` portability; held in reserve as a mitigation
escalation if generation in production shows the prior leaking
through the chosen mitigations).

This is a minor version bump under §18's SemVer-shaped scheme.

## 0.1.7 — 2026-05-06

Cleanup pass on the eval suite during the Stage 4 (resolver,
fetcher, lockfile) implementation. Two issues surfaced where the
suite contradicted the prose:

**`tag-extraction-with-attribute-quote-styles` removed and
replaced with `tag-extraction-rejects-single-quotes`.** Format
§5.3.4 explicitly forbids single-quoted attribute values ("This
is a deliberate restriction to keep the parser small"), but the
old generator-adversary case asserted that both single and double
quotes "must be handled." The case as written tempted permissive
implementations exactly the wrong direction. The replacement
asserts what the prose mandates: a single-quoted `name='...'`
attribute is rejected.

**Input-validation rejection convention pinned to
`expect.rejects = true`.** Per §8.3, input-validation cases use
`expect.rejects = true` to signal the implementation must reject
the input. The resolver, fetcher, and lockfile module evals were
using `expect.returns_error = true` instead, which §8.3 does not
recognize. Those modules' eval suites were updated to use the
canonical `rejects` convention; this is purely a syntactic fix
to the modules, not a format change.

This is a clarification release. Existing implementations
conforming to 0.1.6 prose remain valid; only stale eval entries
were corrected.

## 0.1.6 — 2026-05-05

§5.3.5 had said each non-`example` tag must appear at most once
per module. But seven of the ten canonical modules use multiple
`<intent>` or `<constraints>` blocks (e.g., parser-spec splits
constraints into "must accept" and "must reject" sections; some
modules use a top-level `<intent>` plus per-component intents).
The spec and the modules disagreed.

**Repetition allowed for non-example tags (§5.3.5).** A non-
`example` tag name may now appear multiple times within a module.
When it does, the content of each instance is concatenated in
source order, separated by a single blank line, and the combined
string is the value associated with that tag name in the parsed
module. Example tags remain non-concatenated; each `<example>`
tag is independently addressable by its `name` attribute.

**Same-name nesting still forbidden.** Nesting `<intent>` inside
`<intent>` (etc.) remains a rejection case.

**Eval suite:** `tag-reject-duplicate-non-example` removed (its
asserted behavior is no longer correct). Replaced with positive
case `tag-multiple-non-example-concatenated` verifying the
concatenation semantic.

This is a clarification release. Modules written for 0.1.5 with
unique tags remain valid; the rule has only loosened.

## 0.1.5 — 2026-05-05

Cleanup pass on the eval suite to align it with the 0.1.3 and
0.1.4 subset additions. Surfaced during the production parser
(Stage 2) translation: an existing rejection case asserted that
triple-quoted multi-line basic strings should be rejected, but
0.1.3 had added them to the subset. The eval suite and the
subset disagreed, in the same direction as the original 0.1.3
finding (suite stale, subset updated).

**`toml-reject-multiline-string` → `toml-multiline-basic-string`.**
Replaces the rejection case with a positive case that exercises
multi-line basic string parsing per the 0.1.3 subset.

**Added `toml-multiline-basic-string-line-continuation`.** New
positive case verifying line-ending backslash continuation per
the 0.1.3 subset.

**Added `toml-reject-multiline-literal-string`.** New rejection
case for `'''...'''` (still excluded from the subset).

**Added `toml-multiline-inline-table`.** New positive case
verifying multi-line inline tables per the 0.1.4 subset.

**§14.1 `toml-subset-strict` constraint clarified.** Description
now lists exactly what's excluded after 0.1.3/0.1.4: multi-line
literal strings (not "multi-line strings" generally), and
explicitly names the special-float exclusions (`inf`/`nan`).

This is a clarification release. The eval suite expanded from 70
cases to 73; existing parsers passing 0.1.4 evals still pass
because no positive case was tightened.

## 0.1.4 — 2026-05-05

Surfaced during the Go bootstrap run, second hit of the same
pattern as 0.1.3: §4.8 disallowed newlines inside inline tables,
but the canonical evals.toml files use multi-line inline tables
to express complex eval inputs (a multi-line `module_files` map
embedded in a `[[cases]]` `input`). The subset and the modules
disagreed.

**Newlines and comments allowed inside inline tables (§4.8).**
Whitespace, comments, and newlines within `{ ... }` are now
treated as separators between tokens, matching TOML 1.1's
multi-line inline table extension. Single-line inline tables
remain valid; multi-line is now also valid.

This is a clarification release, not a breaking change. Modules
written for 0.1.3 remain valid; the subset has only grown.

## 0.1.3 — 2026-05-05

Surfaced during the first end-to-end Go bootstrap run: the §4.4
TOML subset excluded multi-line basic strings, but every canonical
module's `commonsformat.toml` uses them for its `description` field.
The subset was inconsistent with the modules it had to parse.

**Multi-line basic strings added to §4.4.** Triple-quoted basic
strings (`"""..."""`) are now part of the subset. Literal newlines
(LF or CRLF) within them are permitted and preserved as LF. The
opening-newline-after-`"""` is stripped per TOML convention. Up to
two adjacent `"` characters may appear inside without terminating.

**Line-ending backslash continuation added.** Within multi-line
basic strings, a line ending with a single `\` joins to the next
line: the backslash, newline, and following leading whitespace are
stripped. Outside multi-line basic strings, an unrecognized `\`
escape remains an error.

**Multi-line literal strings (`'''...'''`) remain excluded.** No
canonical module uses them; YAGNI.

This is a clarification release, not a breaking change. Modules
written for v0.1.2 remain valid; the subset has only grown.
Format-version dependencies on the canonical tooling modules will
update to `^0.1.3` as those modules have other reasons to revise.

## 0.1.2 — 2026-04-30

Audit pass v2. Addresses six edits surfaced by external review of
v0.1.1 plus the orchestrator rename and bootstrap language guidance.

**Format spec eats its own dog food.** A new §0 adds the missing
`<intent>`, `<interface>`, `<avoid>`, and `<threat-model>` tags to
the format-spec module itself. The canonical worked example now
demonstrates the conventions it teaches.

**Tag syntax pinned (§5.3).** Subsections 5.3.1–5.3.7 specify tag
form, recognized names, unknown-tag handling (preserved with
warning, never rejected, for forward compatibility), attribute
quoting (double-quotes only), whitespace tolerance, uniqueness and
nesting rules (cross-name nesting allowed; same-name forbidden),
and code-fence escape for literal closing tags within content.

**Eval input semantics for fixtures (§8.2.1).** Fixture references
of the form `fixture://<name>` resolve to `<module>/fixtures/<name>/`
relative to the eval suite's module root. Eval cases that need
filesystem-shaped input use this protocol; cases that don't use
inline values directly. The fixture protocol is small, requires no
infrastructure beyond what consumers already have, and ships with
the module.

**Mechanical tier definitions (§11).** Deployment tier requirements
are now countable and enforceable by a verifier reading the
lockfile. "Independent family" (which can't be enforced without a
registry) is dropped from mechanical requirements; D2 requires
≥2 distinct `generator_id` values, D3 requires ≥2 distinct runtime
identifiers. Qualitative independence guidance moved to §11.1 as
documented advice rather than enforced policy. Imported prose
review record (§13.1) introduced as a D2+ requirement, making
spec-poisoning mitigation mechanically enforceable.

**Spec poisoning threat model.** The new §0 `<threat-model>` tag
explicitly addresses spec poisoning as the format's primary
residual application-layer attack surface. Imported `commonsformat.md`
files are untrusted prose fed to a generator; consumers SHOULD
review them. At D2 and higher, the review must be recorded in the
lockfile per §13.1 (`reviewed`, `reviewed_at`, `reviewer`,
`prose_hash`). Generator compromise is treated alongside as a
related threat addressed by multi-generator conformance.

**Bootstrap stage ordering corrected.** Stage 6 is now lockfile
generation; Stage 7 is verifier generation; Stage 8 is D1
verification. The previous ordering had the verifier reading a
lockfile that didn't yet exist.

This is a clarification release, not a breaking change. Modules
written for v0.1.1 remain valid; the format-version dependencies
are bumped to ^0.1.2 across the tooling modules to indicate they
conform to the tightened semantics.

## 0.1.1 — 2026-04-27

Audit pass after writing the parser, eval-runner, and resolver spec
modules. Fixes inconsistencies and gaps surfaced by writing those
modules.

- Category execution semantics are now defined by the format (§8.3),
  not punted to runner implementations. Two conformant runners must
  interpret the same case identically.
- Logical Module Structure section added (§9). Defines what a parsed
  module logically contains, separate from concrete representation.
- Constraint structure tightened: constraints in `<constraints>`
  blocks must be named (`name: description` form). Anonymous prose
  about constraints is permitted as commentary but does not
  participate in verification, merging, or conflict detection.
- Format-spec module's prose now contains a `<constraints>` block
  (§14.1) listing the named constraints its eval suite references,
  making the module internally consistent and a complete example of
  itself.
- Tier-enforcement eval cases removed from this module's evals.
  Tier enforcement is the responsibility of a future verifier
  module, not the parser, runner, or resolver.
- Section numbering updated: composition is now §10 (was §9),
  deployment tiers §11, verification axes §12, lockfile §13,
  conformance §14, threat model §15, bootstrap §16, versioning §17.

This is a clarification release, not a breaking change. The format
always intended these things; we just hadn't written them down.

## 0.1.0 — 2026-04-27

Initial draft of the Commons Format format.

- Module structure: `commonsformat.toml`, `commonsformat.md`, `evals.toml`, `LICENSE`
- TOML subset for machine-readable files
- Markdown subset with XML-tagged sections for prose
- Spec composition via merging at the spec layer
- Git-rooted dependency identity, no central registry
- Deployment tiers D0–D3
- Three orthogonal verification axes: eval depth, generator diversity,
  runtime diversity
- Generator-adversary eval category
- Eval packs as merge-only specs

Format is pre-1.0. Breaking changes expected.
