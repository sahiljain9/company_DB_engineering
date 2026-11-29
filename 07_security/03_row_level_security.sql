
-- Enterprise Workforce & Business Analytics
-- Row-Level Security

BEGIN;


-- Department-specific role
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'company_engineering_reader'
    ) THEN
        CREATE ROLE company_engineering_reader
        NOLOGIN;
    END IF;
END;
$$;


GRANT USAGE ON SCHEMA hr
TO company_engineering_reader;

GRANT SELECT ON hr.departments
TO company_engineering_reader;

GRANT SELECT (
    employee_id,
    first_name,
    last_name,
    job_title,
    department_id
)
ON hr.employees
TO company_engineering_reader;


-- Enable row-level security
ALTER TABLE hr.employees
ENABLE ROW LEVEL SECURITY;


-- HR managers can access all employee rows
DROP POLICY IF EXISTS hr_manager_access
ON hr.employees;

CREATE POLICY hr_manager_access
ON hr.employees
FOR ALL
TO company_hr_manager
USING (TRUE)
WITH CHECK (TRUE);


-- Finance managers can read all employee rows
DROP POLICY IF EXISTS finance_read_access
ON hr.employees;

CREATE POLICY finance_read_access
ON hr.employees
FOR SELECT
TO company_finance_manager
USING (TRUE);


-- Engineering readers see Engineering rows only
DROP POLICY IF EXISTS engineering_read_access
ON hr.employees;

CREATE POLICY engineering_read_access
ON hr.employees
FOR SELECT
TO company_engineering_reader
USING (
    department_id IN (
        SELECT department_id
        FROM hr.departments
        WHERE department_name = 'Engineering'
    )
);


COMMIT;


-- Inspect active policies
SELECT
    schemaname,
    tablename,
    policyname,
    roles,
    cmd,
    qual
FROM pg_policies
WHERE schemaname = 'hr'
AND tablename = 'employees';
