-- This DDL describes data shape, not storage. Runtime representation
-- is implementation-defined; choose what is appropriate to the target
-- language and the module's intent. The resolver is a pure function
-- over already-parsed modules; the tables below are the shape of its
-- inputs and outputs, not a persistent store.

CREATE TABLE graph_nodes (
    module_id            TEXT    NOT NULL PRIMARY KEY,
    spec_url             TEXT    NOT NULL,
    version              TEXT    NOT NULL,
    resolved_commit_sha  TEXT
);

CREATE TABLE graph_edges (
    from_module          TEXT    NOT NULL,
    to_module            TEXT    NOT NULL,
    edge_kind            TEXT    NOT NULL CHECK (edge_kind IN ('depends_on', 'extends')),
    PRIMARY KEY (from_module, to_module, edge_kind),
    FOREIGN KEY (from_module) REFERENCES graph_nodes (module_id),
    FOREIGN KEY (to_module)   REFERENCES graph_nodes (module_id)
);

CREATE TABLE merged_specs (
    root_module          TEXT    NOT NULL PRIMARY KEY,
    merged_intent        TEXT    NOT NULL,
    merged_avoid         TEXT    NOT NULL,
    merged_threat_model  TEXT    NOT NULL,
    root_interface       TEXT    NOT NULL,
    completed_at_ms      INTEGER NOT NULL
);

CREATE TABLE merged_constraints (
    root_module          TEXT    NOT NULL,
    constraint_name      TEXT    NOT NULL,
    description          TEXT    NOT NULL,
    contributing_module  TEXT    NOT NULL,
    PRIMARY KEY (root_module, constraint_name),
    FOREIGN KEY (root_module) REFERENCES merged_specs (root_module)
);

CREATE TABLE merged_examples (
    root_module          TEXT    NOT NULL,
    example_name         TEXT    NOT NULL,
    content              TEXT    NOT NULL,
    contributing_module  TEXT    NOT NULL,
    PRIMARY KEY (root_module, example_name),
    FOREIGN KEY (root_module) REFERENCES merged_specs (root_module)
);

CREATE TABLE merged_eval_cases (
    root_module          TEXT    NOT NULL,
    case_name            TEXT    NOT NULL,
    case_class           TEXT    NOT NULL CHECK (case_class IN ('functional', 'adversarial', 'generator_adversary')),
    contributing_module  TEXT    NOT NULL,
    PRIMARY KEY (root_module, case_name),
    FOREIGN KEY (root_module) REFERENCES merged_specs (root_module)
);

CREATE TABLE merged_properties (
    root_module          TEXT    NOT NULL,
    property_name        TEXT    NOT NULL,
    property_value       TEXT    NOT NULL,
    contributing_module  TEXT    NOT NULL,
    PRIMARY KEY (root_module, property_name),
    FOREIGN KEY (root_module) REFERENCES merged_specs (root_module)
);

CREATE TABLE applied_overrides (
    root_module          TEXT    NOT NULL,
    element_path         TEXT    NOT NULL,
    override_value       TEXT    NOT NULL,
    declaring_module     TEXT    NOT NULL,
    PRIMARY KEY (root_module, element_path),
    FOREIGN KEY (root_module) REFERENCES merged_specs (root_module)
);

CREATE TABLE resolution_errors (
    root_module          TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    error_kind           TEXT    NOT NULL CHECK (error_kind IN ('cycle', 'conflict', 'unmet-version', 'missing-dependency', 'merge-bound-exceeded')),
    element_path         TEXT,
    contributing_modules TEXT,
    detail               TEXT    NOT NULL,
    PRIMARY KEY (root_module, ordinal)
);
