
-- Enterprise Workforce & Business Analytics
-- Database Audit Logging

CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.activity_logs (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    schema_name TEXT NOT NULL,

    table_name TEXT NOT NULL,

    operation VARCHAR(10) NOT NULL
        CHECK (
            operation IN ('INSERT', 'UPDATE', 'DELETE')
        ),

    record_id INTEGER NOT NULL,

    old_data JSONB,

    new_data JSONB,

    performed_by TEXT NOT NULL
        DEFAULT CURRENT_USER,

    performed_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS
idx_audit_activity_record
ON audit.activity_logs(
    schema_name,
    table_name,
    record_id
);
