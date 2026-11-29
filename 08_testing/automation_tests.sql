
-- Enterprise Workforce & Business Analytics
-- Automated Database Automation Tests

BEGIN;

DO $$
DECLARE
    original_salary NUMERIC;
    expected_salary NUMERIC;
    original_history_count BIGINT;
    original_audit_count BIGINT;
BEGIN

    -- Test 01: Monthly salary
    IF hr.monthly_salary(60000)
        IS DISTINCT FROM 5000 THEN
        RAISE EXCEPTION 'Monthly salary test failed';
    END IF;

    RAISE NOTICE 'PASS: Monthly salary';


    -- Test 02: Bonus calculation
    IF hr.calculate_bonus(60000, 10)
        IS DISTINCT FROM 6000 THEN
        RAISE EXCEPTION 'Bonus test failed';
    END IF;

    RAISE NOTICE 'PASS: Bonus calculation';


    -- Test 03: Salary classification
    IF hr.salary_category(75000)
        IS DISTINCT FROM 'Mid Salary Band' THEN
        RAISE EXCEPTION 'Salary category test failed';
    END IF;

    RAISE NOTICE 'PASS: Salary classification';


    -- Store original values
    SELECT salary INTO STRICT original_salary
    FROM hr.employees
    WHERE employee_id = 1;

    expected_salary := ROUND(
        original_salary * 1.10, 2
    );

    SELECT COUNT(*) INTO original_history_count
    FROM hr.salary_history
    WHERE employee_id = 1;

    SELECT COUNT(*) INTO original_audit_count
    FROM audit.activity_logs
    WHERE schema_name = 'hr'
      AND table_name = 'employees'
      AND record_id = 1;


    -- Test 04: Salary procedure
    CALL hr.increase_salary(1, 10);

    IF (
        SELECT salary
        FROM hr.employees
        WHERE employee_id = 1
    ) IS DISTINCT FROM expected_salary THEN
        RAISE EXCEPTION 'Salary procedure failed';
    END IF;

    RAISE NOTICE 'PASS: Salary procedure';


    -- Test 05: Salary history trigger
    IF (
        SELECT COUNT(*)
        FROM hr.salary_history
        WHERE employee_id = 1
    ) IS DISTINCT FROM original_history_count + 1 THEN
        RAISE EXCEPTION 'Salary history trigger failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM hr.salary_history
        WHERE employee_id = 1
          AND old_salary = original_salary
          AND new_salary = expected_salary
    ) THEN
        RAISE EXCEPTION 'Incorrect salary history';
    END IF;

    RAISE NOTICE 'PASS: Salary history trigger';


    -- Test 06: Audit logging trigger
    IF (
        SELECT COUNT(*)
        FROM audit.activity_logs
        WHERE schema_name = 'hr'
          AND table_name = 'employees'
          AND record_id = 1
    ) IS DISTINCT FROM original_audit_count + 1 THEN
        RAISE EXCEPTION 'Audit logging failed';
    END IF;

    RAISE NOTICE 'PASS: Audit logging trigger';


    -- Test 07: Invalid salary increase rejected
    BEGIN
        CALL hr.increase_salary(1, -10);

        RAISE EXCEPTION 'Invalid increase accepted'
            USING ERRCODE = '23514';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Invalid salary increase' THEN
                RAISE;
            END IF;
    END;

    RAISE NOTICE 'PASS: Invalid salary increase rejected';


    -- Test 08: Automatic timestamp
    IF (
        SELECT updated_at
        FROM hr.employees
        WHERE employee_id = 1
    ) IS DISTINCT FROM CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'Timestamp trigger failed';
    END IF;

    RAISE NOTICE 'PASS: Automatic timestamp';

    RAISE NOTICE 'All 8 automation tests passed';

END;
$$;

-- Preserve original employee data
ROLLBACK;
