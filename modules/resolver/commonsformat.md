# Commons Format Resolver

A resolver for Commons Format module dependencies.

## Premise

The resolver takes a root module and the set of modules reachable from
it via `depends_on` and `extends`, and produces a merged virtual spec
per the merge algorithm defined by the format.

The resolver does not fetch dependencies from disk or network. It
operates on already-loaded modules. Fetching is a separate concern
handled by the fetcher (a separate spec module). The resolver assumes
its input is a set of parsed modules and a description of which
depends on which.

The resolver does not generate implementations. The merged virtual
spec it produces is the contract a generator consumes; what the
generator does with it is the generator's concern.

## Interface

<intent>
A resolver is a function or component that takes:

- A root parsed module
- A function or interface that, given a dependency declaration
  (spec URL, version constraint, optionally commit), returns the
  resolved parsed module for that dependency

And returns either:

- A merged virtual spec — a structure containing the unioned
  intent, constraints, anti-patterns, examples, threat-model
  content, evals, and properties from all modules in the dependency
  closure, with the merge algorithm's rules applied
- A resolution error — a structured description of why merging
  failed (cycle, conflict, unmet constraint, etc.)

The resolver is implementation-language-agnostic. The structure of
the merged virtual spec and the resolution error is defined by the
format; how a particular implementation represents them is the
consumer's choice.

Typed signature (using this module's `schema.sql` vocabulary):

```
resolve(
    root: TEXT,
    lookup: (spec_url: TEXT, version_constraint: TEXT, commit: TEXT) -> Module
) -> merged_specs | [resolution_errors]
```

A successful return populates `merged_specs` along with the
contributing rows in `merged_constraints`, `merged_examples`,
`merged_eval_cases`, `merged_properties`, and `applied_overrides`.
A failed return populates `resolution_errors` rows and does not
populate `merged_specs`.
</intent>

## What the resolver does

<constraints>
- walks-dependency-graph: starting from the root, discovers all
  reachable modules via depends_on and extends declarations
- detects-cycles: a cycle in the dependency graph is detected and
  reported as a resolution error
- resolves-version-constraints: for each dependency declaration,
  selects the highest version satisfying the constraint
- topological-merge-order: contributions to the merged spec are
  applied in topological order from leaves to root
- detects-conflicts: conflicts in constraints, evals, properties, or
  examples are detected and reported
- applies-overrides: explicit overrides declared in dependency
  entries resolve conflicts as specified
- produces-deterministic-output: the same input graph produces
  byte-identical merged virtual specs
</constraints>

## What the resolver does not do

<avoid>
- Fetching from network or filesystem. The resolver receives modules
  already loaded; fetching is the fetcher's responsibility.
- Parsing modules. Modules are already parsed when handed to the
  resolver.
- Running evals. The merged virtual spec contains evals; running
  them is the eval runner's job.
- Generating implementations. The merged virtual spec is input to a
  generator; the resolver does not invoke generation.
- Modifying input modules. Modules passed in are read-only inputs;
  the merged virtual spec is a new structure.
</avoid>

## Merge contributions

The merge algorithm is specified by format-spec §11.4. The
resolver implements that algorithm; the format is canonical.

The resolver-specific concerns — how conflicts are reported, how
overrides are applied, how the merge result is structured for
downstream consumption — are described in subsequent sections of
this spec. Those are implementation contracts the resolver adds on
top of the format's algorithmic specification.

## Conflicts and overrides

<intent>
A conflict arises when two contributing modules declare the same
named element with different content. Conflicts are detected during
merging and reported with enough information to identify which
modules contributed the conflicting elements.

A depending module may declare overrides for a specific dependency:

```
[[depends_on]]
spec = "..."
version = "..."

[depends_on.overrides]
constraints.uses-redis = "ignore"
properties.requires_logging = false
```

Overrides resolve conflicts at merge time. An overridden element is
either omitted from the merge ("ignore") or replaced with the
override's literal value. Overrides are recorded in the merge result
so consumers auditing the contract can see what was suppressed.

Conflicts without overrides cause the resolver to return a
resolution error. The merge does not partially complete and proceed
with conflicts unaddressed.
</intent>

## Extension semantics

<intent>
A module declaring `extends` follows the same merge logic as
`depends_on` with two differences:

- The extending module's content takes precedence on conflicts
  without requiring explicit overrides for every conflicting element
- The extending module's evals are unioned with the parent's; an
  implementation passing the extended module's evals also
  semantically passes the parent's evals (since the parent's evals
  are now part of the extended suite)

A module may extend at most one parent. Extension does not preclude
declaring additional `depends_on` dependencies; extension is one
edge in the graph, depends_on declarations are other edges.
</intent>

## Threat model

<threat-model>
The resolver operates on potentially adversarial dependency graphs.
A malicious module could attempt:

- Pathological cycles (very long, indirect)
- Pathological diamond conflicts that obscure their conflict nature
- Pathological merge expansions where the merged spec is much
  larger than any individual contributor (decompression-bomb style)
- Override declarations that hide conflicting content from auditing

The resolver mitigates by:

- Detecting cycles regardless of length
- Reporting conflicts with full provenance (which modules
  contributed what)
- Bounding merge output relative to inputs (refusing to produce
  merged specs above a configurable size limit)
- Recording overrides explicitly in merge output so they cannot be
  hidden

A buggy resolver that produces incorrect merges silently is the
worst failure mode. Consumers depending on the merged spec to
generate implementations would generate against a contract that
isn't what they declared. The resolver must be correct or fail
loudly; it must not be subtly wrong.
</threat-model>

## Verification

This module's eval suite tests the resolver on synthetic dependency
graphs with known expected merges. Cases cover the merge algorithm
itself, conflict detection, override application, cycle detection,
and version constraint resolution.

A consumer generating a resolver implementation iterates against
this module's evals until conformance. They then have a working
resolver that can be composed with their parser and eval runner to
form a complete Commons Format toolchain.
