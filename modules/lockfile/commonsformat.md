# Commons Format Lockfile

Lockfile generation and verification for Commons Format.

## Premise

The lockfile records the resolved state of a consumer's dependency
tree. It pins each transitive dependency to a specific commit SHA,
records content checksums for tamper detection, and captures
verification results so that subsequent regenerations or audits can
confirm the same contract was used.

The lockfile structure is specified by format-spec §14. This module
specifies the operations that produce and verify lockfiles.

There are two operations:

- **Generate**: given a resolved dependency tree (modules at
  specific commits with their content), produce a lockfile.
- **Verify**: given a lockfile and a set of fetched modules,
  confirm that the modules match the lockfile's recorded
  checksums and pinned commits.

## Interface

<intent>
A lockfile tool exposes two operations.

**Generate** takes:
- A root module
- The set of resolved dependencies (each with: spec URL, version,
  resolved commit SHA, fetched content)
- Optionally, verification results from running eval suites against
  generated implementations
- The deployment tier the consumer targeted

And produces:
- A lockfile structure conforming to format-spec §14

**Verify** takes:
- A lockfile structure
- A set of currently-fetched modules (each with: spec URL,
  resolved commit SHA, fetched content)

And produces:
- A verification result indicating whether each module matches the
  lockfile's recorded state, and which (if any) have diverged

The lockfile tool does not fetch (that is the fetcher's job), does
not resolve (that is the resolver's job), and does not generate
implementations. It records and verifies.

Typed signatures (using this module's `schema.sql` vocabulary):

```
generate(
    root_module_name: TEXT,
    root_spec_hash: TEXT,
    resolved_deps: [locked_modules],
    verification: [module_verification_results],
    prose_review: [module_prose_review],
    applied_packs: [module_applied_packs],
    applied_overrides: [module_applied_overrides],
    deployment_tier: TEXT
) -> lockfiles

verify(
    lockfile: lockfiles,
    fetched: [(spec_url: TEXT, resolved_commit_sha: TEXT, content: BLOB)]
) -> [verify_results]
```
</intent>

## What the lockfile tool must do

<constraints>
- canonical-output: lockfile generation is deterministic. The same
  inputs (modulo timestamps) produce byte-identical lockfile output
- record-pinned-commits: every transitive dependency has its
  resolved commit SHA recorded, regardless of whether the original
  declaration used a tag, branch, or SHA
- record-checksums: each module's content checksum is computed and
  recorded, allowing later detection of tampered content
- record-verification-axes: verification results (eval depth,
  generator diversity, runtime diversity, applied eval packs) are
  recorded per format-spec §14
- detect-tampered-content: verification compares fetched content
  against recorded checksums; mismatches are reported
- detect-pinned-commit-mismatch: if a tag has moved since the
  lockfile was created (resolved commit differs from recorded),
  this is reported
- preserve-verification-claims: claims about verification
  (deployment tier, eval depth achieved) survive in the lockfile
  and are not silently dropped during regeneration
</constraints>

## What the lockfile tool must NOT do

<avoid>
- Fetching content. The lockfile tool operates on already-fetched
  modules.
- Resolving dependencies. The resolver produces the resolved tree
  that becomes lockfile input.
- Verifying implementations against eval suites. The eval runner
  does that. The lockfile tool records the runner's results.
- Updating itself silently. If a consumer's dependency state has
  changed, the lockfile tool reports the change; updating the
  lockfile is an explicit operation, not a side effect.
- Hiding override applications. Overrides applied during merging
  are visible in the lockfile per format-spec §11.5.
</avoid>

## Lockfile format

The lockfile structure is fully specified in format-spec §14.
Implementations of this module produce and verify lockfiles
conforming to that specification.

The lockfile is itself a TOML file (§4 subset). It is hand-readable
in principle — for audit and debugging — but is generated and
modified by tooling, not edited directly by consumers.

## Threat model

<threat-model>
The lockfile is a trust-critical artifact. Its purpose is detecting
unauthorized changes to dependency content. Specific threats:

- A dependency repository whose content was tampered with after
  the lockfile was generated. Detected by content checksum
  mismatch on verify.
- A tag that was moved to point at a different commit. Detected by
  resolved-commit mismatch on verify.
- A lockfile from a different consumer's project being submitted
  in place of the legitimate one. Detected by root_hash mismatch
  if the lockfile records the root module's hash.
- A modified lockfile (an attacker editing recorded checksums to
  match tampered content). The lockfile itself can be tracked in
  the consumer's version control; commit-level diffs reveal
  unauthorized modifications.

The lockfile does not defend against:

- A compromised generator. Recorded checksums confirm content is
  unchanged since fetch, but if the original fetched content was
  malicious, the lockfile will faithfully record that malicious
  content.
- A compromised verifier. The runner's verification results are
  recorded as the runner reported them; the lockfile cannot
  validate the runner.

These limits mean the lockfile is one layer of defense, not the
only one. Consumers at higher deployment tiers should combine
lockfiles with multi-generator conformance, signature verification,
and source review.
</threat-model>

## Verification

This module's eval suite tests lockfile generation against known
inputs (does the produced lockfile have the right structure and
content?) and verification against synthetic divergent states (does
verify catch a tampered checksum, a moved tag, etc.?).

A consumer generating a lockfile implementation iterates against
this eval suite. Once it conforms, the implementation can be
composed with the consumer's resolver and fetcher to produce a
complete dependency-management toolchain.
