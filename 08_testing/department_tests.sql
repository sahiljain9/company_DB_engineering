
-- Enterprise Database Engineering
-- Automated Department Tests

DO $$
BEGIN

    -- Test 1: Validate department count
    IF (SELECT COUNT(*) FROM hr.departments) <> 5 THEN
        RAISE EXCEPTION 'Test 1 failed: Invalid department count';
    END IF;

    RAISE NOTICE 'Test 1 passed: Department count';


    -- Test 2: Validate Dublin department count
    IF (
        SELECT COUNT(*)
        FROM hr.departments
        WHERE location = 'Dublin'
    ) <> 2 THEN
        RAISE EXCEPTION 'Test 2 failed: Invalid Dublin count';
    END IF;

    RAISE NOTICE 'Test 2 passed: Location filtering';


    -- Test 3: Validate unique constraint
    BEGIN

        INSERT INTO hr.departments
            (department_name, location)
        VALUES
            ('Engineering', 'London');

        RAISE EXCEPTION 'Test 3 failed: Duplicate accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'Test 3 passed: Unique constraint';
    END;


    -- Test 4: Validate NOT NULL constraint
    BEGIN

        INSERT INTO hr.departments
            (department_name, location)
        VALUES
            (NULL, 'Dublin');

        RAISE EXCEPTION 'Test 4 failed: NULL accepted';

    EXCEPTION
        WHEN not_null_violation THEN
            RAISE NOTICE 'Test 4 passed: NOT NULL constraint';
    END;


    RAISE NOTICE 'All department tests passed';

END;
$$;

