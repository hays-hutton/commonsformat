-- This DDL describes data shape, not storage. Runtime representation
-- is implementation-defined; choose what is appropriate to the target
-- language and the module's intent. The verifier is a pure policy
-- evaluator that reads evidence (eval results, lockfile state) and
-- produces a verification decision. The tables below are the shape
-- of that decision and its supporting evidence, not a database.

CREATE TABLE verification_decisions (
    spec_hash            TEXT    NOT NULL,
    declared_tier        TEXT    NOT NULL CHECK (declared_tier IN ('D0', 'D1', 'D2', 'D3')),
    outcome              TEXT    NOT NULL CHECK (outcome IN ('tier-met', 'tier-not-met', 'evidence-incomplete')),
    decided_at_ms        INTEGER NOT NULL,
    format_spec_version  TEXT    NOT NULL,
    PRIMARY KEY (spec_hash, declared_tier)
);

CREATE TABLE unmet_requirements (
    spec_hash            TEXT    NOT NULL,
    declared_tier        TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    requirement_kind     TEXT    NOT NULL CHECK (requirement_kind IN ('eval-depth', 'generator-diversity', 'runtime-diversity', 'constraint-coverage', 'prose-review', 'formal-artifact')),
    requirement_detail   TEXT    NOT NULL,
    PRIMARY KEY (spec_hash, declared_tier, ordinal),
    FOREIGN KEY (spec_hash, declared_tier) REFERENCES verification_decisions (spec_hash, declared_tier)
);

CREATE TABLE axis_evidence (
    spec_hash            TEXT    NOT NULL,
    axis                 TEXT    NOT NULL CHECK (axis IN ('eval-depth', 'generator-diversity', 'runtime-diversity')),
    achieved_value       TEXT    NOT NULL,
    PRIMARY KEY (spec_hash, axis)
);
