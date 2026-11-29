
-- Enterprise Database Engineering
-- Employee Data and Constraint Tests

BEGIN;

DO $$
BEGIN

    -- Test 1: Total employee count
    IF (SELECT COUNT(*) FROM hr.employees) <> 10000 THEN
        RAISE EXCEPTION 'Test 1 failed: Employee count';
    END IF;

    RAISE NOTICE 'Test 1 passed: Employee count';


    -- Test 2: Unique employee emails
    IF (
        SELECT COUNT(DISTINCT email)
        FROM hr.employees
    ) <> 10000 THEN
        RAISE EXCEPTION 'Test 2 failed: Duplicate emails';
    END IF;

    RAISE NOTICE 'Test 2 passed: Unique emails';


    -- Test 3: Salary validation
    IF EXISTS (
        SELECT 1
        FROM hr.employees
        WHERE salary < 0
    ) THEN
        RAISE EXCEPTION 'Test 3 failed: Negative salary';
    END IF;

    RAISE NOTICE 'Test 3 passed: Salary validation';


    -- Test 4: Orphan employee records
    IF EXISTS (
        SELECT 1
        FROM hr.employees AS e
        LEFT JOIN hr.departments AS d
            ON e.department_id = d.department_id
        WHERE d.department_id IS NULL
    ) THEN
        RAISE EXCEPTION 'Test 4 failed: Orphan records';
    END IF;

    RAISE NOTICE 'Test 4 passed: Referential integrity';


    -- Test 5: Department distribution
    IF EXISTS (
        SELECT d.department_id
        FROM hr.departments AS d
        LEFT JOIN hr.employees AS e
            ON d.department_id = e.department_id
        GROUP BY d.department_id
        HAVING COUNT(e.employee_id) <> 2000
    ) THEN
        RAISE EXCEPTION 'Test 5 failed: Department distribution';
    END IF;

    RAISE NOTICE 'Test 5 passed: Department distribution';


    -- Test 6: Foreign key enforcement
    BEGIN

        UPDATE hr.employees
        SET department_id = -1
        WHERE email = 'employee1@example.com';

        RAISE EXCEPTION 'Test 6 failed: Invalid department accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Test 6 passed: Foreign key constraint';
    END;


    -- Test 7: CHECK constraint enforcement
    BEGIN

        UPDATE hr.employees
        SET salary = -5000
        WHERE email = 'employee1@example.com';

        RAISE EXCEPTION 'Test 7 failed: Negative salary accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'Test 7 passed: CHECK constraint';
    END;


    -- Test 8: Department deletion protection
    BEGIN

        DELETE FROM hr.departments
        WHERE department_id = 1;

        RAISE EXCEPTION
            'Test 8 failed: Department deletion allowed';

    EXCEPTION
        WHEN restrict_violation OR foreign_key_violation THEN
            RAISE NOTICE
                'Test 8 passed: ON DELETE RESTRICT';
    END;


    RAISE NOTICE 'All 8 employee tests passed';

END;
$$;

ROLLBACK;

