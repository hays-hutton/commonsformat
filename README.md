# Commons Format

A format for shipping verifiable intent. Consumers generate their
own implementations rather than installing shared compiled code;
the artifact is words; the contract is an eval suite.

## Where to start

If you're new to Commons Format:

1. Read `OVERVIEW.md` — the one-page introduction.
2. Read `format/commonsformat.md` — the canonical specification.

If you want to bootstrap a working Commons Format installation:

1. Read `modules/bootstrap/commonsformat.md` — the end-to-end
   procedure.
2. Follow it with your preferred LLM and target language.

## What's here

### Documentation

- `OVERVIEW.md` — one-page introduction to the format

### The format itself (foundational)

- `format/` — the canonical Commons Format specification.
  Everything else depends on this.

### Toolchain modules

The nine toolchain modules below all live under `modules/`.

**Bootstrap layer (D0):**

- `parser-bootstrap/` — minimal parser, the seed crystal. Used once
  to start the chain, then retired.

**Production tooling (D1+ targets):**

- `parser/` — production parser
- `eval-runner/` — executes eval suites
- `resolver/` — merges dependency graphs
- `fetcher/` — fetches Git-rooted dependencies
- `lockfile/` — generates and verifies lockfiles
- `orchestrator/` — orchestrates code generation, including the
  iteration loop
- `verifier/` — enforces deployment tier policy

**Orchestration:**

- `bootstrap/` — the end-to-end procedure that ties everything
  together; includes a CLI prompt suitable for any generator tool

## What you do not find here

No executable code. No reference parsers, no compiled tools, no
sample implementations in any specific language. The format ships
words; consumers generate code locally during a one-time bootstrap
that takes 15-60 minutes with an LLM.

This is intentional. The format's security thesis is that shared
bytes are the vulnerability and per-consumer divergent generation
fragments the attack surface. Shipping reference implementations
would reintroduce the shared-bytes problem at exactly the layer
where the format is supposed to demonstrate its philosophy.

## Module structure

Every module follows the same shape:

```
my-module/
├── commonsformat.toml      # metadata + dependencies
├── commonsformat.md        # canonical prose with tagged sections
├── evals.toml              # the conformance contract
├── schema.sql              # optional data shape (pinned SQLite-subset DDL)
├── LICENSE                 # MPL-2.0
└── README.md               # optional, for repo browsers
```

Studying the ten modules in this repo as worked examples is the
fastest way to understand the conventions for writing your own.

Note that within this monorepo, each module's directory name drops
the `commonsformat-` namespace prefix. The module's TOML `name`
field retains the full form (`commonsformat-format`,
`commonsformat-parser`, etc.) — that is the global identity used in
cross-module `depends_on` references.

## Status

Format version 0.2, repo tagged v0.1.3 (format-spec at v0.2.0).

The format is intentionally minimal at this stage; extension
happens through real use revealing what the format needs to
address.

See `format/CHANGELOG.md` for what changed in each audit pass.

## License

All modules and documentation are licensed under the Mozilla Public
License, version 2.0 (MPL-2.0). The format does not mandate licensing
for modules built on top of it; authors choose appropriate licenses
for their domains.
