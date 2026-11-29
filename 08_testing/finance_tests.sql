
-- Automated Finance Tests

BEGIN;

DO $$
BEGIN

    -- Test 01: Payroll count
    IF (SELECT COUNT(*) FROM finance.payroll)
        <> 60000 THEN
        RAISE EXCEPTION 'Payroll count failed';
    END IF;

    RAISE NOTICE 'PASS: Payroll count';


    -- Test 02: Gross salary calculation
    IF EXISTS (
        SELECT 1
        FROM finance.payroll
        WHERE gross_salary <> basic_salary + bonus
    ) THEN
        RAISE EXCEPTION 'Gross salary failed';
    END IF;

    RAISE NOTICE 'PASS: Gross salary';


    -- Test 03: Net salary calculation
    IF EXISTS (
        SELECT 1
        FROM finance.payroll
        WHERE net_salary <>
            basic_salary + bonus - deductions
    ) THEN
        RAISE EXCEPTION 'Net salary failed';
    END IF;

    RAISE NOTICE 'PASS: Net salary';


    -- Test 04: Negative net salary
    IF EXISTS (
        SELECT 1
        FROM finance.payroll
        WHERE net_salary < 0
    ) THEN
        RAISE EXCEPTION 'Negative salary detected';
    END IF;

    RAISE NOTICE 'PASS: Non-negative salary';


    -- Test 05: Duplicate monthly payroll
    IF EXISTS (
        SELECT employee_id, pay_month
        FROM finance.payroll
        GROUP BY employee_id, pay_month
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Duplicate payroll detected';
    END IF;

    RAISE NOTICE 'PASS: Unique monthly payroll';


    -- Test 06: Expense count
    IF (SELECT COUNT(*) FROM finance.expenses)
        <> 5000 THEN
        RAISE EXCEPTION 'Expense count failed';
    END IF;

    RAISE NOTICE 'PASS: Expense count';


    -- Test 07: Department budgets
    IF (SELECT COUNT(*)
        FROM finance.department_budgets) <> 5 THEN
        RAISE EXCEPTION 'Budget count failed';
    END IF;

    RAISE NOTICE 'PASS: Department budgets';


    -- Test 08: Bonus count
    IF (SELECT COUNT(*) FROM finance.bonuses)
        <> 2000 THEN
        RAISE EXCEPTION 'Bonus count failed';
    END IF;

    RAISE NOTICE 'PASS: Bonus count';


    -- Test 09: Deduction count
    IF (SELECT COUNT(*) FROM finance.deductions)
        <> 10000 THEN
        RAISE EXCEPTION 'Deduction count failed';
    END IF;

    RAISE NOTICE 'PASS: Deduction count';


    -- Test 10: Monthly payroll completeness
    IF EXISTS (
        SELECT employee_id
        FROM finance.payroll
        GROUP BY employee_id
        HAVING COUNT(*) <> 6
    ) THEN
        RAISE EXCEPTION 'Incomplete payroll';
    END IF;

    RAISE NOTICE 'PASS: Monthly payroll completeness';

    RAISE NOTICE 'All 10 finance tests passed';

END;
$$;

ROLLBACK;
