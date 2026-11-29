
-- Enterprise Workforce & Business Analytics
-- Automated Security Tests

BEGIN;


-- Test 01: Employee directory access
SET LOCAL ROLE company_employee;

DO $$
BEGIN
    IF (
        SELECT COUNT(*)
        FROM hr.employee_directory
    ) <> 10000 THEN
        RAISE EXCEPTION 'Directory access failed';
    END IF;

    RAISE NOTICE 'PASS: Employee directory access';
END;
$$;


-- Test 02: Employee salary access denied
DO $$
BEGIN
    BEGIN
        PERFORM salary
        FROM hr.employees
        LIMIT 1;

        RAISE EXCEPTION 'Salary access incorrectly allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Employee salary denied';
    END;
END;
$$;

RESET ROLE;


-- Test 03: Analyst can read analytics
SET LOCAL ROLE company_data_analyst;

DO $$
BEGIN
    IF (
        SELECT total_employees
        FROM hr.company_analytics
    ) <> 10000 THEN
        RAISE EXCEPTION 'Analytics access failed';
    END IF;

    RAISE NOTICE 'PASS: Analyst analytics access';
END;
$$;


-- Test 04: Analyst cannot update salary
DO $$
BEGIN
    BEGIN
        UPDATE hr.employees
        SET salary = 100
        WHERE employee_id = 1;

        RAISE EXCEPTION 'Analyst update incorrectly allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Analyst update denied';
    END;
END;
$$;

RESET ROLE;


-- Test 05: Finance can read salary
SET LOCAL ROLE company_finance_manager;

DO $$
BEGIN
    IF (
        SELECT salary
        FROM hr.employees
        WHERE employee_id = 1
    ) IS NULL THEN
        RAISE EXCEPTION 'Finance salary access failed';
    END IF;

    RAISE NOTICE 'PASS: Finance salary access';
END;
$$;


-- Test 06: Finance cannot read employee email
DO $$
BEGIN
    BEGIN
        PERFORM email
        FROM hr.employees
        LIMIT 1;

        RAISE EXCEPTION 'Finance email access allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Finance email denied';
    END;
END;
$$;

RESET ROLE;


-- Test 07: Engineering row-level security
SET LOCAL ROLE company_engineering_reader;

DO $$
BEGIN
    IF (
        SELECT COUNT(employee_id)
        FROM hr.employees
    ) <> 2000 THEN
        RAISE EXCEPTION 'Engineering RLS failed';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM hr.employees AS e
        JOIN hr.departments AS d
            ON e.department_id = d.department_id
        WHERE d.department_name <> 'Engineering'
    ) THEN
        RAISE EXCEPTION 'Unauthorized rows visible';
    END IF;

    RAISE NOTICE 'PASS: Engineering RLS';
END;
$$;

RESET ROLE;


-- Test 08: HR can update salary
SET LOCAL ROLE company_hr_manager;

DO $$
DECLARE
    previous_salary NUMERIC;
BEGIN
    SELECT salary INTO STRICT previous_salary
    FROM hr.employees
    WHERE employee_id = 1;

    CALL hr.increase_salary(1, 10);

    IF (
        SELECT salary
        FROM hr.employees
        WHERE employee_id = 1
    ) IS DISTINCT FROM
        ROUND(previous_salary * 1.10, 2)
    THEN
        RAISE EXCEPTION 'HR salary update failed';
    END IF;

    RAISE NOTICE 'PASS: HR salary update';
END;
$$;


-- Test 09: HR cannot modify audit logs
DO $$
BEGIN
    BEGIN
        DELETE FROM audit.activity_logs
        WHERE record_id = 1;

        RAISE EXCEPTION 'Audit deletion incorrectly allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Audit deletion denied';
    END;
END;
$$;

RESET ROLE;


-- Test 10: Employee cannot execute HR procedure
SET LOCAL ROLE company_employee;

DO $$
BEGIN
    BEGIN
        CALL hr.increase_salary(1, 10);

        RAISE EXCEPTION 'Unauthorized procedure execution';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Unauthorized procedure denied';
    END;
END;
$$;

RESET ROLE;


-- Preserve original data
ROLLBACK;

DO $$
BEGIN
    RAISE NOTICE 'All 10 security tests passed';
END;
$$;
