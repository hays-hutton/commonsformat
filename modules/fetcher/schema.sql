-- This DDL describes data shape, not storage. Runtime representation
-- is implementation-defined; choose what is appropriate to the target
-- language and the module's intent. The fetcher's outputs are raw
-- bytes plus resolution metadata; the tables below declare those
-- shapes. The optional cache may or may not be persisted; the cache
-- table's existence here describes shape, not storage policy.

CREATE TABLE fetch_results (
    spec_url             TEXT    NOT NULL,
    reference            TEXT    NOT NULL,
    resolved_commit_sha  TEXT    NOT NULL,
    reference_kind       TEXT    NOT NULL CHECK (reference_kind IN ('tag', 'branch', 'commit')),
    fetched_at_ms        INTEGER NOT NULL,
    PRIMARY KEY (spec_url, reference)
);

CREATE TABLE fetched_files (
    spec_url             TEXT    NOT NULL,
    reference            TEXT    NOT NULL,
    file_path            TEXT    NOT NULL,
    content              BLOB    NOT NULL,
    PRIMARY KEY (spec_url, reference, file_path),
    FOREIGN KEY (spec_url, reference) REFERENCES fetch_results (spec_url, reference)
);

CREATE TABLE fetch_errors (
    spec_url             TEXT    NOT NULL,
    reference            TEXT    NOT NULL,
    error_kind           TEXT    NOT NULL CHECK (error_kind IN ('network', 'not-found', 'reference-not-found', 'size-exceeded', 'recursion-depth-exceeded', 'authentication-required', 'other')),
    detail               TEXT,
    PRIMARY KEY (spec_url, reference)
);

CREATE TABLE cache_entries (
    spec_url             TEXT    NOT NULL,
    resolved_commit_sha  TEXT    NOT NULL,
    file_path            TEXT    NOT NULL,
    content              BLOB    NOT NULL,
    cached_at_ms         INTEGER NOT NULL,
    PRIMARY KEY (spec_url, resolved_commit_sha, file_path)
);

CREATE INDEX cache_entries_by_commit ON cache_entries (resolved_commit_sha);
