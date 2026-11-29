
-- Enterprise Workforce & Business Analytics
-- Role-Based Access Control

DO $$
BEGIN

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'company_hr_manager'
    ) THEN
        CREATE ROLE company_hr_manager NOLOGIN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'company_finance_manager'
    ) THEN
        CREATE ROLE company_finance_manager NOLOGIN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'company_data_analyst'
    ) THEN
        CREATE ROLE company_data_analyst NOLOGIN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'company_employee'
    ) THEN
        CREATE ROLE company_employee NOLOGIN;
    END IF;

END;
$$;


-- Verify roles
SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole
FROM pg_roles
WHERE rolname IN (
    'company_hr_manager',
    'company_finance_manager',
    'company_data_analyst',
    'company_employee'
)
ORDER BY rolname;
