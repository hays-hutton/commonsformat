# Commons Format

**A format for shipping verifiable intent.**

Commons Format is a way to describe software so that consumers generate
their own implementations rather than installing shared compiled
code. The artifact is words; the contract is an eval suite; each
consumer's running code is divergent and locally generated.

## Why this exists

Frontier AI models can now find software exploits autonomously.
This changes the security calculus: when an attacker can spend
$12,500 to find a CVE in a popular library, every consumer of that
library is exposed by the same shared bytes. Defense becomes a
token-spending contest where the side spending more on hardening
wins — but only if defenders aren't all running the same code as
each other.

Commons Format's bet: **shared bytes are the vulnerability**. By
distributing intent and evals rather than compiled artifacts, and
by letting each consumer generate divergent implementations against
the same contract, the application-code attack surface fragments.
A single exploit no longer hits everyone. Attackers must spend
tokens against each consumer's unique implementation rather than
amortizing one discovery across thousands of targets.

The format does not solve runtime, OS, or hardware-layer
vulnerabilities. It addresses application code, which is where
most current attacks live.

## What a Commons Format module looks like

A module is a folder:

```
my-module/
├── commonsformat.toml      # metadata + dependencies
├── commonsformat.md        # canonical prose with tagged sections
├── evals.toml         # the conformance contract
├── schema.sql         # optional data shape (pinned SQLite-subset DDL)
├── LICENSE
└── README.md          # optional
```

The prose describes intent, constraints, anti-patterns, interface,
and threat model in human-readable Markdown with extractable
XML-style tagged sections:

```markdown
<intent>
A token-bucket rate limiter that isolates limits per key,
adds jitter to prevent thundering herd, and degrades
gracefully under load.
</intent>

<constraints>
- no-fixed-window: must not use fixed-window counters
- no-global-locks: must not use global locking
</constraints>
```

The eval suite is machine-readable test cases organized by
category — `functional`, `adversarial`, `generator-adversary` —
each with input, expected behavior, and (optionally) a `verifies`
list naming which constraints it tests:

```toml
[[adversarial]]
name = "thundering-herd-at-boundary"
category = "timing"
input = { limit = 100, clients = 1000, synchronized_at_ms = 1000 }
expect = { max_concurrent_at_reset_lt = 200 }
verifies = ["no-fixed-window"]
```

## How consumers use it

A consumer wanting to use a module:

1. **Resolves** dependencies — the module's `depends_on` declarations
   are followed to produce a merged virtual spec covering the module
   and its transitive dependencies.
2. **Generates** an implementation — the merged spec is fed to a
   code generator (Claude, GPT, etc.) that produces source code in
   the consumer's target language.
3. **Verifies** the implementation — the eval runner executes the
   merged eval suite against the generated code. Iteration continues
   until conformance.
4. **Locks** the state — a lockfile records which spec commits and
   which generators produced the verified implementation.

The consumer never installs anyone else's compiled code. Their
running implementation is unique to their machine, their generator
choice, and their generation seed.

## Deployment tiers

Verification rigor matches deployment context. Consumers declare
the tier appropriate to their use:

| Tier | Context | Required verification |
|------|---------|----------------------|
| **D0** | Personal / experimental | Functional cases pass |
| **D1** | Internal production | + adversarial cases, all constraints verified |
| **D2** | Network-exposed | + generator-adversary cases, multi-generator conformance |
| **D3** | Critical infrastructure | + multi-runtime conformance, formal artifacts where applicable |

Higher tiers require evidence on more verification axes. The
verifier enforces tier requirements as the final gate before
deployment.

## Composition

Modules merge at the **spec layer**, not the implementation layer.
When module A declares `depends_on` module B, the resolver merges
B's spec content (intent, constraints, evals) into A's, producing
a single merged virtual spec. The consumer generates one
implementation against the merged contract.

There is no runtime linking, no interface contract between
dependent implementations, no version-skew between linked
libraries. The merge happens before generation; what runs is one
unified piece of generated code.

## Identity and distribution

Modules are identified by their **Git-rooted URL**:

```
github.com/jane/specs/rate-limiting@v1.2.0
```

The repository URL is the module's identity. There is no central
registry. Forking is the natural disagreement mechanism — a fork at
a different URL is a different module. Lockfiles pin commit SHAs
for reproducibility and tamper detection.

## What's in the v0.1 ecosystem

Ten canonical modules describe the format and provide its tooling:

- **`commonsformat-format`** — the format specification itself
- **`commonsformat-parser-bootstrap`** — D0 minimal parser, the seed
- **`commonsformat-parser`** — production parser
- **`commonsformat-eval-runner`** — executes eval suites
- **`commonsformat-resolver`** — merges dependency graphs
- **`commonsformat-fetcher`** — fetches Git-rooted dependencies
- **`commonsformat-lockfile`** — generates and verifies lockfiles
- **`commonsformat-orchestrator`** — orchestrates code generation and
  the iteration loop
- **`commonsformat-verifier`** — enforces deployment tier policy
- **`commonsformat-bootstrap`** — end-to-end bootstrap procedure

None ship executable code. Each is prose plus evals. Consumers
generate the actual tooling locally during a one-time bootstrap
that takes 15-60 minutes with an LLM and a typical generator CLI.

## Bootstrap

A consumer encountering Commons Format for the first time:

1. Clones the canonical modules
2. Reads the format-spec prose
3. Runs the bootstrap procedure (described in `commonsformat-bootstrap`)
   with their preferred code generator
4. Ends with a working D1 toolchain in their target language

After bootstrap, the consumer can use any Commons Format module by
running their generated tooling against it. Their toolchain and
their installed code are unique to them.

## What this is not

- **Not a package manager** — distribution uses Git; no central
  registry, no resolver service, no infrastructure to operate
- **Not a runtime** — modules describe intent, not behavior; the
  generator produces the runtime artifact
- **Not language-bound** — modules are language-agnostic;
  consumers choose their target language at generation time
- **Not OSS replacement** — Commons Format is for code that benefits
  from divergent implementations and fragmented attack surface;
  much code (formal libraries, performance-critical primitives,
  legacy interop) is still better served by traditional OSS

## Status

Version 0.1, draft. Breaking changes expected before 1.0. The
format is intentionally minimal at this stage; extension happens
through real use revealing what the format needs to address.

## License

The format-spec and tooling modules are licensed under MPL-2.0.
The format does not mandate licensing for modules built on top of
it; authors choose appropriate licenses for their domains.
