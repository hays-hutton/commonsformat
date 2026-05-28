# Commons Format Bootstrap

The end-to-end Commons Format bootstrap process.

## Premise

This module describes how a consumer goes from no toolchain to a
working D1 Commons Format installation. It is the one document a person
encountering Commons Format for the first time needs to read.

The bootstrap depends on three things being available to the
consumer:

1. A clone of the canonical Commons Format modules (this one plus the
   eight others it depends on)
2. A capable code generator (Claude, GPT, or equivalent) accessible
   via a CLI or API
3. The consumer's local environment with their preferred target
   language toolchain installed

Given these, the bootstrap process produces a working Commons Format
installation that can resolve, fetch, generate, and verify any
Commons Format module the consumer wants to use.

The bootstrap process is itself a Commons Format module, embodying its
own thesis: even the act of installing Commons Format is described as
intent + evals, not as shipped code. The "implementation" of this
module is the consumer running through the procedure with an LLM.

## Interface

<intent>
The bootstrap process takes:

- A code generator the consumer can invoke (assumed capable of
  reading prose and producing source code in the target language)
- A target language identifier (the language the toolchain will be
  generated in)
- A clone of the canonical Commons Format modules
- The consumer's environment (filesystem, package manager,
  whatever the target language requires)

And produces:

- A working Commons Format toolchain in the target language, consisting
  of generated implementations of: parser, eval-runner, resolver,
  fetcher, lockfile tool, orchestrator, and verifier
- A lockfile recording which generators produced which
  implementations and which commits of the spec modules were used

The procedure is sequential and deterministic in structure (the
order of steps is fixed), though stochastic in detail (each
generation step depends on the generator's output, which varies).
</intent>

## The bootstrap procedure

<intent>
The bootstrap proceeds in stages, each producing artifacts the
next stage depends on. The stages are:

**Stage 0 — Read the format.** The consumer reads the format-spec
module's `commonsformat.md` directly. No tooling exists yet; eyes are
the parser. The consumer also reads this module to understand the
journey ahead.

**Stage 1 — Generate the bootstrap parser.**

*Stage 1.0 — Prepare the bootstrap parser's fixtures.* The bootstrap
parser's evals reference the four canonical sibling modules
(`commonsformat-format`, `commonsformat-parser`,
`commonsformat-eval-runner`, `commonsformat-resolver`) and one
synthetic negative-case fixture (`no-commonsformat-toml`). Populate
`commonsformat-parser-bootstrap/fixtures/` by copying each sibling
module in full and constructing the synthetic fixture (a directory
containing a README and no `commonsformat.toml`). This is a
bootstrap-only preparation step: parser-bootstrap ships without these
fixtures by design, because committing them would duplicate canonical
sibling content into the same release. Other modules' fixture gaps
are addressed at the stages that surface them, by their respective
spec authors.

*Stage 1.1 — Generate the parser.* The consumer prompts the
generator with the format-spec prose plus the bootstrap parser spec
module's prose, asking for a parser implementation in the target
language. The result is iteratively verified against the bootstrap
parser's eval suite — the consumer runs the cases by hand or with a
small custom test harness in the target language. Iteration continues
until conformance.

The bootstrap parser is D0. It does not need to be elegant or fast.
It needs to read the bootstrap-relevant spec modules correctly.

**Stage 2 — Generate the production parser.**

*Stage 2.0 — Prepare the parser's synthetic fixtures.* The
production parser eval suite references nine synthetic fixtures
that exercise specific module shapes:

- `valid-minimal` — smallest legal Commons Format module
- `valid-no-evals` — module without `verifies` or `evals.toml`
- `valid-with-evals` — module declaring `verifies = "./evals.toml"`
- `module-with-intent-and-constraints` — has both tagged sections
- `malformed-toml` — `commonsformat.toml` violates the §4 subset
- `duplicate-key-in-commonsformat-toml` — same key declared twice
- `no-commonsformat-toml` — directory missing the required toml
- `no-commonsformat-md` — directory missing the required prose
- `no-license` — directory missing the required LICENSE

Author each as a directory under
`commonsformat-parser/fixtures/<name>/`. These are *test data*,
not copies of canonical content; designing them is part of Stage 2.
They do not ship in the spec repo (gitignored), and are
regenerated/amended at each bootstrap run.

*Stage 2.1 — Generate the production parser.* Using the bootstrap
parser to read the production parser spec module, the consumer
prompts the generator to produce a production parser. The
production parser is iteratively verified against the merged eval
suite of (format-spec + parser), restricted to cases the parser
can interpret per format-spec §9.3 (cases whose input shape
addresses parsing concerns; resolver/lockfile/verifier cases are
skipped with a "category not supported" indication and surfaced
to those tools' stages).

The bootstrap parser is now redundant for new development but
remains as the trusted seed.

**Stage 3 — Generate the eval runner.** The production parser
reads the eval runner spec module. The consumer prompts the
generator to produce an eval runner. The eval runner is verified
manually at first (running known cases against known
implementations), then automatically once the runner can run its
own eval suite.

After this stage, all verification is mechanical. The consumer no
longer needs to inspect outputs by hand.

**Stage 4 — Generate the resolver, fetcher, and lockfile tool.**

*Stage 4.0 — Prepare the Stage 4 tools' synthetic fixtures.* The
fetcher and lockfile eval suites reference fixtures via the
`fixture://<name>` protocol; the resolver does not. Author each
as a directory under the corresponding module's `fixtures/`:

- `commonsformat-fetcher/fixtures/repo/<owner>/<repo>/<path>/`
  — a synthetic repository tree containing a module's content
  at a notional ref. The fetcher's eval cases use
  `fixture://repo/jane/specs/rate-limiting@<ref>`-style URIs;
  the fixture directory is the cached content the fetcher
  returns when asked. A small `refs.toml` alongside the module
  files maps tag/branch names to commit SHAs the fetcher
  reports as resolved.
- `commonsformat-fetcher/fixtures/nonexistent-repo/` —
  intentionally empty placeholder; absence-of-content drives
  the `repo_not_found` case.
- `commonsformat-lockfile/fixtures/single-dep/`,
  `commonsformat-lockfile/fixtures/three-deps/`,
  `commonsformat-lockfile/fixtures/module-content-A/`,
  `commonsformat-lockfile/fixtures/lockfile-A/`,
  `commonsformat-lockfile/fixtures/state-matches-A/` —
  resolved-tree shapes the lockfile generator and verifier
  cases consume. Each is a directory of module content (for
  generation) or a saved lockfile + matching state (for
  verification).

These fixtures are bootstrap-time test data, not module
content; they are gitignored. The resolver has no fixture
references in its evals.toml.

*Stage 4.1 — Generate the tools.* Each is generated and
verified using the now-mechanical pipeline. Order matters:
fetcher and resolver before lockfile, since lockfile reads
their outputs. The fetcher is generated as a verifier-shaped
component: at D1, network access is not part of the contract;
a fetcher that reads from a local cache directory satisfies
the eval suite. Real Git/HTTP fetching is a follow-up
implementation detail that does not change conformance.

**Stage 5 — Generate the orchestrator.**

*Stage 5.0 — Prepare the orchestrator's synthetic fixtures.* The
orchestrator's eval suite references fixtures via `fixture://<name>`
URIs that stand in for merged-spec inputs and consumer-supplied
prompt augmentations. Author each as a directory under
`commonsformat-orchestrator/fixtures/<name>/`:

- `simple-spec/` — a minimal merged virtual spec the orchestrator
  feeds into the generator. Contents are a single
  `merged.md` file containing one `<intent>` section and one
  `<constraints>` section, plus a `merged.toml` file recording the
  spec metadata. This is the input most cases hand to the
  orchestrator; the mock generator does not need to read the bytes,
  only the orchestrator's own bookkeeping (spec hash, sections
  listed) sees them.
- `spec-with-all-tags/` — a merged virtual spec exercising every
  tag the orchestrator must pass through to the generator
  (`<intent>`, `<constraints>`, `<avoid>`, `<interface>`,
  `<threat-model>`, plus an `<example>` block). One `merged.md`
  file with all five tags present, plus the example.
- `style-guide-A/` — a small consumer-supplied augmentation file
  used by the `context-augmentations-included` case. A single
  `style-guide.md` of plain-text style notes the orchestrator
  forwards to the generator unchanged.
- `spec-with-schema/` — a merged virtual spec that carries a
  `schema.sql`, used by the `schema-framing-reaches-generator`
  case to confirm the orchestrator forwards both the DDL and the
  schema-as-shape framing (constraint `frame-schema-as-shape`,
  format-spec §8.7). Contents are a `merged.md` with one
  `<intent>` section whose intent does NOT call for persistence, a
  `merged.toml` recording spec metadata, and a `schema.sql` of a
  single `CREATE TABLE` carrying the standard §8.2 shape-not-storage
  header comment. The `echo-context` mock reports back what the
  orchestrator placed in the prompt; the case asserts the schema
  content and the framing text are both present.
- `spec-with-schema-persistent/` — a variant of the above whose
  `<intent>` explicitly specifies durable persistence, used by the
  `schema-framing-conditions-on-intent-not-categorical-ban`
  generator-adversary case. Same `schema.sql`; the intent prose is
  the only difference. The case asserts the orchestrator still
  emits the (conditional) schema-as-shape framing and does not
  inject a categorical "do not use a database" directive — because
  for this module a database-backed implementation is correct.

These fixtures are bootstrap-time test data, not module content;
they are gitignored. The mock generators referenced by the eval
suite (`always-pass`, `fail-then-pass`, `echo-prompt-fail-then-pass`,
`fail-three-times-then-pass`, `deterministic-fail-then-pass`,
`always-fail`, `fail-with-improving-pass-rate`, `slow-always-fail`,
`high-token-fail`, `echo-context`, `echo-language`,
`echo-augmentations`) are scripted behaviors the orchestrator's
test harness implements; they are not separate fixture files.

*Stage 5.1 — Generate the orchestrator.* This step is recursive in
a delightful way: the orchestrator is itself generated by a
generator. The generated orchestrator can then be used for
subsequent generations, including regenerating itself with refined
prompts under its own iteration logic. From this point forward,
generation-and-verification cycles are mechanically owned by the
orchestrator rather than driven by hand.

For mechanical conformance the orchestrator only needs a Generator
interface plus a budget-respecting iteration loop; real LLM
invocation is a follow-up implementation detail that does not change
conformance. Mock generators provide reproducible inputs, mirroring
the way the fetcher's eval suite is satisfied by a
local-cache-backed implementation rather than real network access.

**Stage 6 — Generate the lockfile tool's lockfile.** Using the
resolver, fetcher, and lockfile tool generated in Stage 4, the
consumer records the bootstrap state: which modules were resolved
at which commits, which generator produced each implementation,
which evals passed at which thresholds.

**Stage 7 — Generate the verifier.**

*Stage 7.0 — Prepare the verifier's synthetic fixture.* The
verifier's eval suite references one fixture via `fixture://<name>`:

- `evidence-A/` — a synthetic evidence bundle the
  `same-evidence-same-result` case feeds the verifier twice to
  assert determinism. Contents are a single `evidence.toml`
  recording a tier (`D1`), an eval-results summary
  (`functional = "pass"`, `adversarial = "pass"`), and the
  declared-constraints + verifying-cases pair the verifier needs
  to render its verdict. The mock evidence does not need to be
  byte-identical to a real lockfile; the case's contract is
  determinism, which the verifier achieves by reading the same
  evidence twice and producing identical results.

This fixture is bootstrap-time test data, not module content; it
is gitignored. The other verifier eval cases use inline values
directly, exercising the policy gate's branches without
filesystem I/O.

*Stage 7.1 — Generate the verifier.* With the lockfile available,
the consumer generates the verifier. The verifier reads the
lockfile and confirms whether the deployment tier requirements are
met for each generated tool. This is the closing stage of the
bootstrap chain.

**Stage 8 — Verify D1.** The verifier examines the lockfile and
the eval results. If all production tools pass their respective
eval suites at the D1 thresholds, the toolchain is D1-conformant.

The consumer now has a working Commons Format installation.
</intent>

## Recommended bootstrap target language

<intent>
The format itself is language-agnostic. Consumers may bootstrap a
toolchain in any language they prefer. However, choices vary
substantially in how easy the bootstrap is, and the recommendation
below exists so that a fresh consumer doesn't pick the hardest path
by accident.

**Go (1.21+) — recommended.** Go's standard library covers the
operations bootstrap tools need: HTTP fetching, TOML parsing
through a well-known library, SHA-256 hashing, JSON serialization,
file system operations, and Git interaction through `os/exec`. Go
produces single-binary tools that ship cleanly without an
interpreter or runtime dependency. From a security architecture
perspective (see DEPLOYMENT-ARCHITECTURE.md), Go is closer to "a
production tool you deploy" than an interpreter-hosted tool would
be; the bootstrap toolchain is a long-lived artifact in a
consumer's environment and benefits from this property.

**Python (3.11+) — supported.** Python has stdlib coverage for HTTP
and SHA, with `tomllib` providing TOML parsing in 3.11+. Bootstrap
in Python is fast and well-understood. Disadvantages: requires a
Python interpreter at deployment time, slower than Go, and the
interpreter itself is a substantial trusted-base addition that the
security architecture argues against for production tooling. Fine
for experimental or learning bootstrap; less ideal as the long-term
toolchain.

**Rust — supported but harder.** Rust's standard library lacks HTTP
and TOML, which means bootstrap implementations either depend on
third-party crates (acceptable but adds dependencies to the
trusted base) or implement these protocols manually (substantial
work). The format does not preclude Rust, but a fresh consumer
choosing Rust as their first bootstrap should expect more work
than Go or Python.

**Other languages.** Any language with HTTP, TOML, SHA-256, and
file I/O can host a Commons Format toolchain. The format makes no
language-specific assumptions. Consumers comfortable with their
chosen language should pick it.

The recommendation is just guidance for the first-time bootstrap.
A consumer who has already bootstrapped in one language can use
that toolchain to bootstrap a second toolchain in any other
language, with the second bootstrap being mechanical because the
first toolchain handles parsing, resolution, and verification.
</intent>

## The CLI prompt

<intent>
The bootstrap procedure can be embodied as a prompt that a typical
generator CLI tool executes. The prompt below is suitable for
Claude Code, the OpenAI CLI, or any equivalent tool that can read
files, write files, and invoke a generator iteratively.

```
You are bootstrapping Commons Format. Follow this procedure exactly:

1. Read /commonsformat-format/commonsformat.md. This is the format
   specification. You will refer back to it constantly.

2. Read /commonsformat-bootstrap/commonsformat.md. This is the procedure
   you are executing now.

3. For each module below, in order:
     commonsformat-parser-bootstrap
     commonsformat-parser
     commonsformat-eval-runner
     commonsformat-resolver
     commonsformat-fetcher
     commonsformat-lockfile
     commonsformat-orchestrator
     commonsformat-verifier

   Do the following:
     a. Prepare the module's fixtures, if any. Fixtures are
        bootstrap-time test data referenced by the module's evals
        via `fixture://<name>` URIs (per format-spec §9.2.1).
        They are gitignored — not committed to the spec repo —
        because some are sibling-module copies (drift hazard) and
        the rest are test data authored against the implementation
        surface in hand. Each module's commonsformat.md describes
        its required fixtures in a "Stage X.0" section. Specifically:
          - commonsformat-parser-bootstrap: copy the four canonical
            sibling modules into fixtures/, plus synthetic
            no-commonsformat-toml/ (Stage 1.0).
          - commonsformat-parser: author the nine synthetic
            fixtures listed (Stage 2.0).
          - Subsequent modules: author whichever synthetic fixtures
            their evals.toml references, against the implementation
            surface as it emerges.
     b. Read the module's commonsformat.md.
     c. If the module declares depends_on, read each dependency's
        commonsformat.md and merge the contracts (intent, constraints,
        interface, evals).
     d. Generate an implementation in <target language> that
        satisfies the merged contract.
     e. Generate a test harness in <target language> that runs the
        merged eval suite against the implementation.
     f. Run the test harness. If any cases fail, examine the
        failures, refine the implementation, and rerun. Iterate
        until all cases pass.
     g. Save the implementation and test results to disk.

4. Once all modules have conformant implementations:
     a. Use the resolver, fetcher, and lockfile tool to generate
        a lockfile recording the bootstrap state.
     b. Use the verifier to check D1 compliance.
     c. Report the verification result.

5. If all modules pass D1 verification, the bootstrap is complete.
   Output the lockfile path and the toolchain location.

The target language is: <target language>
The generator to use is: <generator identifier>
```

A consumer running this prompt with a capable CLI tool gets a
working Commons Format installation in 15 to 60 minutes depending on
generator speed and iteration count. The prompt is reproducible:
the same generator on the same modules will produce conformant
toolchains, even though specific generated code will differ.
</intent>

## What this module does NOT do

<avoid>
- Provide reference implementations. The bootstrap is described,
  not shipped as code. Each consumer's bootstrap produces a
  toolchain unique to their target language and chosen generator.
- Mandate a specific CLI tool. The prompt is generic; any
  generator CLI capable of file I/O and iterative execution can
  run it.
- Specify the consumer's iteration strategy in detail. Some
  generators benefit from explicit instruction to fix specific
  failures; others work better with broad prompts. The bootstrap
  description is pragmatic; the consumer adapts.
- Verify generators themselves. The format assumes the consumer
  chose a generator they trust. Verification of generator
  trustworthiness is out of scope for this module; multi-generator
  conformance at higher tiers is the format's mitigation.
</avoid>

## Threat model

<threat-model>
The bootstrap process is the riskiest moment in a Commons Format
consumer's relationship with the format. Threats:

- A compromised generator producing malicious tools that pass the
  eval suites because the eval suites didn't anticipate the
  malice. Mitigation at bootstrap: run the bootstrap a second time
  with a different generator and compare results. Mitigation in
  ongoing operation: multi-generator conformance at D2+ for any
  production deployment.

- A compromised module clone (the consumer fetched tampered
  modules from a malicious source). Mitigation: verify module
  signatures or content hashes against a trusted reference before
  starting the bootstrap. The format's lockfile mechanism handles
  ongoing verification but cannot bootstrap itself.

- A consumer's local environment compromised before the bootstrap
  begins. Out of scope; if the consumer's machine is compromised,
  no software-level mitigation in this module is sufficient.

- The bootstrap procedure itself being subtly wrong, leading the
  consumer to produce non-conformant tools they trust. Mitigation:
  the eval suites at each stage catch non-conformance. A
  conformant tool that secretly does something extra is the
  generator-compromise threat above; mitigation is multi-generator
  conformance.

The bootstrap is D0 by nature — the consumer is operating on
trusted seed material in their own environment. Any production
deployment downstream of the bootstrap requires its own
appropriate-tier verification, separate from the bootstrap itself.
</threat-model>

## Verification

This module's eval suite tests the end state of a successful
bootstrap. It does not test the bootstrap procedure itself; it
tests whether the procedure's outputs constitute a working Open
Spec installation.

A consumer who has completed the bootstrap can run this module's
eval suite as a final acceptance check. If the cases pass, the
bootstrap was successful. If they fail, specific gaps are
identified.

Tooling that wraps the bootstrap procedure (a CLI command,
ultimately) ends by running this eval suite and reports the result
to the consumer.
