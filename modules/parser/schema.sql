-- This DDL describes data shape, not storage. Runtime representation
-- is implementation-defined; choose what is appropriate to the target
-- language and the module's intent. The parser is a pure function
-- from a module directory to a Module structure; the tables below are
-- the shape of that structure, not a database the parser maintains.

CREATE TABLE modules (
    path                 TEXT    NOT NULL PRIMARY KEY,
    name                 TEXT    NOT NULL,
    version              TEXT    NOT NULL,
    description          TEXT    NOT NULL,
    license              TEXT    NOT NULL,
    commonsformat        TEXT    NOT NULL,
    has_eval_suite       BOOLEAN NOT NULL,
    has_schema           BOOLEAN NOT NULL
);

CREATE TABLE module_authors (
    module_path          TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    author_name          TEXT    NOT NULL,
    email                TEXT,
    url                  TEXT,
    PRIMARY KEY (module_path, ordinal),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE module_dependencies (
    module_path          TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    spec_url             TEXT    NOT NULL,
    version_constraint   TEXT,
    git_ref              TEXT,
    commit_sha           TEXT,
    edge_kind            TEXT    NOT NULL CHECK (edge_kind IN ('depends_on', 'extends')),
    PRIMARY KEY (module_path, ordinal),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE tagged_sections (
    module_path          TEXT    NOT NULL,
    tag_name             TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    content              TEXT    NOT NULL,
    PRIMARY KEY (module_path, tag_name, ordinal),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE named_constraints (
    module_path          TEXT    NOT NULL,
    constraint_name      TEXT    NOT NULL,
    description          TEXT    NOT NULL,
    PRIMARY KEY (module_path, constraint_name),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE module_examples (
    module_path          TEXT    NOT NULL,
    example_name         TEXT    NOT NULL,
    content              TEXT    NOT NULL,
    PRIMARY KEY (module_path, example_name),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE eval_cases (
    module_path          TEXT    NOT NULL,
    case_name            TEXT    NOT NULL,
    case_class           TEXT    NOT NULL CHECK (case_class IN ('functional', 'adversarial', 'generator_adversary')),
    category             TEXT    NOT NULL,
    description          TEXT    NOT NULL,
    input_blob           BLOB    NOT NULL,
    expect_blob          BLOB    NOT NULL,
    severity             TEXT    NOT NULL DEFAULT 'error' CHECK (severity IN ('info', 'warn', 'error', 'critical')),
    PRIMARY KEY (module_path, case_name),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE eval_case_verifies (
    module_path          TEXT    NOT NULL,
    case_name            TEXT    NOT NULL,
    constraint_name      TEXT    NOT NULL,
    PRIMARY KEY (module_path, case_name, constraint_name)
);

CREATE TABLE eval_properties (
    module_path          TEXT    NOT NULL,
    property_name        TEXT    NOT NULL,
    property_value       TEXT    NOT NULL,
    PRIMARY KEY (module_path, property_name),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE schema_tables (
    module_path          TEXT    NOT NULL,
    table_name           TEXT    NOT NULL,
    PRIMARY KEY (module_path, table_name),
    FOREIGN KEY (module_path) REFERENCES modules (path)
);

CREATE TABLE schema_columns (
    module_path          TEXT    NOT NULL,
    table_name           TEXT    NOT NULL,
    column_name          TEXT    NOT NULL,
    column_type          TEXT    NOT NULL CHECK (column_type IN ('INTEGER', 'REAL', 'TEXT', 'BLOB', 'TIMESTAMP', 'BOOLEAN')),
    ordinal              INTEGER NOT NULL,
    is_not_null          BOOLEAN NOT NULL DEFAULT FALSE,
    is_in_primary_key    BOOLEAN NOT NULL DEFAULT FALSE,
    default_literal      TEXT,
    PRIMARY KEY (module_path, table_name, column_name),
    FOREIGN KEY (module_path, table_name) REFERENCES schema_tables (module_path, table_name)
);

CREATE TABLE parse_violations (
    module_path          TEXT    NOT NULL,
    ordinal              INTEGER NOT NULL,
    kind                 TEXT    NOT NULL,
    detail               TEXT    NOT NULL,
    file_path            TEXT,
    line_number          INTEGER,
    PRIMARY KEY (module_path, ordinal)
);
