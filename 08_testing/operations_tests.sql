
-- Automated Operations Tests

BEGIN;

DO $$
BEGIN

    -- Test 01
    IF (SELECT COUNT(*) FROM hr.attendance)
        <> 30000 THEN
        RAISE EXCEPTION 'Attendance count failed';
    END IF;
    RAISE NOTICE 'PASS: Attendance count';


    -- Test 02
    IF (SELECT COUNT(*) FROM hr.leave_requests)
        <> 2000 THEN
        RAISE EXCEPTION 'Leave count failed';
    END IF;
    RAISE NOTICE 'PASS: Leave count';


    -- Test 03
    IF (SELECT COUNT(*) FROM operations.projects)
        <> 100 THEN
        RAISE EXCEPTION 'Project count failed';
    END IF;
    RAISE NOTICE 'PASS: Project count';


    -- Test 04
    IF (SELECT COUNT(*)
        FROM operations.project_members)
        <> 2000 THEN
        RAISE EXCEPTION 'Project members count failed';
    END IF;
    RAISE NOTICE 'PASS: Project members count';


    -- Test 05
    IF (SELECT COUNT(*) FROM operations.tasks)
        <> 5000 THEN
        RAISE EXCEPTION 'Task count failed';
    END IF;
    RAISE NOTICE 'PASS: Task count';


    -- Test 06
    IF EXISTS (
        SELECT 1 FROM hr.attendance
        WHERE hours_worked < 0
    ) THEN
        RAISE EXCEPTION 'Invalid working hours';
    END IF;
    RAISE NOTICE 'PASS: Working hours';


    -- Test 07
    IF EXISTS (
        SELECT 1 FROM hr.leave_requests
        WHERE total_days <= 0
    ) THEN
        RAISE EXCEPTION 'Invalid leave duration';
    END IF;
    RAISE NOTICE 'PASS: Leave duration';


    -- Test 08
    IF EXISTS (
        SELECT 1
        FROM operations.tasks AS t
        LEFT JOIN operations.project_members AS m
            ON t.project_id = m.project_id
            AND t.assigned_to = m.employee_id
        WHERE m.employee_id IS NULL
    ) THEN
        RAISE EXCEPTION 'Invalid task assignment';
    END IF;
    RAISE NOTICE 'PASS: Task assignment';


    -- Test 09
    IF EXISTS (
        SELECT 1
        FROM operations.projects AS p
        JOIN operations.tasks AS t
            ON p.project_id = t.project_id
        WHERE p.status = 'COMPLETED'
        AND t.status <> 'COMPLETED'
    ) THEN
        RAISE EXCEPTION 'Incomplete completed project';
    END IF;
    RAISE NOTICE 'PASS: Project completion';


    -- Test 10
    IF EXISTS (
        SELECT 1
        FROM operations.projects AS p
        LEFT JOIN operations.tasks AS t
            ON p.project_id = t.project_id
        GROUP BY p.project_id
        HAVING COUNT(t.task_id) <> 50
    ) THEN
        RAISE EXCEPTION 'Project task count failed';
    END IF;
    RAISE NOTICE 'PASS: Project task completeness';


    RAISE NOTICE 'All 10 operations tests passed';

END;
$$;

ROLLBACK;
