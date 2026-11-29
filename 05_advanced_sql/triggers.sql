
-- Enterprise Workforce & Business Analytics
-- Database Automation and Triggers


-- Add automatic update timestamp column
ALTER TABLE hr.employees
ADD COLUMN IF NOT EXISTS updated_at
TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP;


-- Trigger Function 01: Automatic timestamp
CREATE OR REPLACE FUNCTION hr.update_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;

    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS
trg_employee_updated_at
ON hr.employees;

CREATE TRIGGER trg_employee_updated_at
BEFORE UPDATE ON hr.employees
FOR EACH ROW
EXECUTE FUNCTION hr.update_timestamp();


-- Trigger Function 02: Salary history
CREATE OR REPLACE FUNCTION hr.record_salary_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO hr.salary_history (
        employee_id,
        old_salary,
        new_salary,
        changed_by
    )
    VALUES (
        OLD.employee_id,
        OLD.salary,
        NEW.salary,
        CURRENT_USER
    );

    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS
trg_employee_salary_history
ON hr.employees;

CREATE TRIGGER trg_employee_salary_history
AFTER UPDATE OF salary ON hr.employees
FOR EACH ROW
WHEN (OLD.salary IS DISTINCT FROM NEW.salary)
EXECUTE FUNCTION hr.record_salary_change();


-- Trigger Function 03: Employee activity audit
CREATE OR REPLACE FUNCTION audit.log_employee_activity()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN

        INSERT INTO audit.activity_logs (
            schema_name,
            table_name,
            operation,
            record_id,
            new_data
        )
        VALUES (
            TG_TABLE_SCHEMA,
            TG_TABLE_NAME,
            TG_OP,
            NEW.employee_id,
            TO_JSONB(NEW) - 'email'
        );

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN

        INSERT INTO audit.activity_logs (
            schema_name,
            table_name,
            operation,
            record_id,
            old_data,
            new_data
        )
        VALUES (
            TG_TABLE_SCHEMA,
            TG_TABLE_NAME,
            TG_OP,
            NEW.employee_id,
            TO_JSONB(OLD) - 'email',
            TO_JSONB(NEW) - 'email'
        );

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        INSERT INTO audit.activity_logs (
            schema_name,
            table_name,
            operation,
            record_id,
            old_data
        )
        VALUES (
            TG_TABLE_SCHEMA,
            TG_TABLE_NAME,
            TG_OP,
            OLD.employee_id,
            TO_JSONB(OLD) - 'email'
        );

        RETURN OLD;

    END IF;

    RETURN NULL;
END;
$$;


DROP TRIGGER IF EXISTS
trg_employee_activity_audit
ON hr.employees;

CREATE TRIGGER trg_employee_activity_audit
AFTER INSERT OR UPDATE OR DELETE
ON hr.employees
FOR EACH ROW
EXECUTE FUNCTION audit.log_employee_activity();
