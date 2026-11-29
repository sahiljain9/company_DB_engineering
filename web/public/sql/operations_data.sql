
-- Attendance and Operations Synthetic Data

BEGIN;


-- 30,000 attendance records
INSERT INTO hr.attendance (
    employee_id,
    attendance_date,
    check_in,
    check_out,
    status
)
SELECT
    e.employee_id,
    d.attendance_date::DATE,

    CASE
        WHEN s.status IN ('PRESENT', 'REMOTE')
        THEN TIME '09:00'
        ELSE NULL
    END,

    CASE
        WHEN s.status IN ('PRESENT', 'REMOTE')
        THEN TIME '17:00'
        ELSE NULL
    END,

    s.status

FROM hr.employees AS e

CROSS JOIN generate_series(
    DATE '2026-11-23',
    DATE '2026-11-25',
    INTERVAL '1 day'
) AS d(attendance_date)

CROSS JOIN LATERAL (
    SELECT CASE
        WHEN (e.employee_id +
              EXTRACT(DAY FROM d.attendance_date)::INTEGER)
              % 20 = 0
            THEN 'ABSENT'

        WHEN (e.employee_id +
              EXTRACT(DAY FROM d.attendance_date)::INTEGER)
              % 10 = 0
            THEN 'LEAVE'

        WHEN e.employee_id % 5 = 0
            THEN 'REMOTE'

        ELSE 'PRESENT'
    END AS status
) AS s;


-- 2,000 leave requests
INSERT INTO hr.leave_requests (
    employee_id,
    leave_type,
    start_date,
    end_date,
    status,
    reason
)
SELECT
    employee_id,

    CASE employee_id % 3
        WHEN 0 THEN 'ANNUAL'
        WHEN 1 THEN 'SICK'
        ELSE 'PERSONAL'
    END,

    DATE '2026-12-01' + (employee_id % 20),

    DATE '2026-12-03' + (employee_id % 20),

    CASE
        WHEN employee_id % 5 = 0 THEN 'PENDING'
        WHEN employee_id % 7 = 0 THEN 'REJECTED'
        ELSE 'APPROVED'
    END,

    'Synthetic leave request'

FROM hr.employees
ORDER BY employee_id
LIMIT 2000;


-- 100 company projects
INSERT INTO operations.projects (
    project_name,
    department_id,
    manager_id,
    start_date,
    end_date,
    budget,
    status
)
SELECT
    'Enterprise Project ' || n,

    d.department_id,

    (
        SELECT MIN(e.employee_id)
        FROM hr.employees AS e
        WHERE e.department_id = d.department_id
    ),

    DATE '2026-01-01' + (n % 180),

    DATE '2026-12-31',

    ROUND(
        (50000 + RANDOM() * 450000)::NUMERIC,
        2
    ),

    CASE n % 4
        WHEN 0 THEN 'PLANNED'
        WHEN 1 THEN 'IN_PROGRESS'
        WHEN 2 THEN 'COMPLETED'
        ELSE 'IN_PROGRESS'
    END

FROM generate_series(1, 100) AS g(n)

JOIN (
    SELECT
        department_id,
        ROW_NUMBER() OVER (
            ORDER BY department_id
        ) AS rn
    FROM hr.departments
) AS d
ON d.rn = (n % 5) + 1;


-- 2,000 project memberships
-- Twenty employees per project
INSERT INTO operations.project_members (
    project_id,
    employee_id,
    project_role,
    joined_at
)
SELECT
    p.project_id,
    e.employee_id,

    CASE
        WHEN e.employee_id = p.manager_id
            THEN 'Project Manager'
        ELSE 'Team Member'
    END,

    p.start_date

FROM operations.projects AS p

CROSS JOIN LATERAL (
    SELECT employee_id
    FROM hr.employees
    WHERE department_id = p.department_id
    ORDER BY employee_id
    LIMIT 20
) AS e;


-- 5,000 project tasks
-- Fifty tasks per project
INSERT INTO operations.tasks (
    project_id,
    assigned_to,
    task_title,
    priority,
    status,
    created_at,
    due_date,
    estimated_hours,
    actual_hours
)
SELECT
    p.project_id,
    m.employee_id,

    'Task ' || n || ' - ' || p.project_name,

    CASE n % 4
        WHEN 0 THEN 'LOW'
        WHEN 1 THEN 'MEDIUM'
        WHEN 2 THEN 'HIGH'
        ELSE 'CRITICAL'
    END,

    CASE
        WHEN p.status = 'COMPLETED'
            THEN 'COMPLETED'
        WHEN p.status = 'PLANNED'
            THEN 'TODO'
        WHEN n % 4 = 0
            THEN 'TODO'
        WHEN n % 4 = 1
            THEN 'IN_PROGRESS'
        WHEN n % 4 = 2
            THEN 'REVIEW'
        ELSE 'COMPLETED'
    END,

    p.start_date,

    p.start_date + 30 + (n % 60),

    8 + (n % 32),

    CASE
        WHEN p.status = 'PLANNED' THEN 0
        ELSE n % 40
    END

FROM operations.projects AS p

CROSS JOIN generate_series(1, 50) AS g(n)

JOIN (
    SELECT
        project_id,
        employee_id,
        ROW_NUMBER() OVER (
            PARTITION BY project_id
            ORDER BY employee_id
        ) AS rn
    FROM operations.project_members
) AS m
ON m.project_id = p.project_id
AND m.rn = (n % 20) + 1;


-- 3,500 task activity records
INSERT INTO operations.task_updates (
    task_id,
    updated_by,
    update_message,
    updated_at
)
SELECT
    task_id,
    assigned_to,
    'Synthetic task progress update',
    created_at::TIMESTAMPTZ + INTERVAL '1 day'
FROM operations.tasks
WHERE status <> 'TODO'
ORDER BY task_id
LIMIT 3500;


COMMIT;

ANALYZE hr.attendance;
ANALYZE hr.leave_requests;
ANALYZE operations.projects;
ANALYZE operations.project_members;
ANALYZE operations.tasks;
ANALYZE operations.task_updates;
