
-- Enterprise Operations Analytics


-- Query 01: Daily attendance summary
SELECT
    attendance_date,
    COUNT(*) AS total_employees,
    COUNT(*) FILTER (
        WHERE status = 'PRESENT'
    ) AS present,
    COUNT(*) FILTER (
        WHERE status = 'ABSENT'
    ) AS absent,
    COUNT(*) FILTER (
        WHERE status = 'REMOTE'
    ) AS remote,
    COUNT(*) FILTER (
        WHERE status = 'LEAVE'
    ) AS on_leave
FROM hr.attendance
GROUP BY attendance_date
ORDER BY attendance_date;


-- Query 02: Department attendance rate
SELECT
    d.department_name,
    COUNT(*) AS total_records,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE a.status IN ('PRESENT', 'REMOTE')
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS attendance_percentage
FROM hr.attendance AS a
JOIN hr.employees AS e
    ON a.employee_id = e.employee_id
JOIN hr.departments AS d
    ON e.department_id = d.department_id
GROUP BY d.department_name;


-- Query 03: Employee working hours
SELECT
    e.employee_id,
    e.first_name,
    SUM(a.hours_worked) AS total_hours
FROM hr.employees AS e
JOIN hr.attendance AS a
    ON e.employee_id = a.employee_id
GROUP BY e.employee_id, e.first_name
ORDER BY total_hours DESC NULLS LAST
LIMIT 20;


-- Query 04: Leave request summary
SELECT
    leave_type,
    status,
    COUNT(*) AS total_requests,
    SUM(total_days) AS total_days
FROM hr.leave_requests
GROUP BY leave_type, status;


-- Query 05: Pending leave requests
SELECT
    e.first_name,
    l.leave_type,
    l.start_date,
    l.end_date,
    l.total_days
FROM hr.leave_requests AS l
JOIN hr.employees AS e
    ON l.employee_id = e.employee_id
WHERE l.status = 'PENDING'
ORDER BY l.start_date
LIMIT 20;


-- Query 06: Projects by department
SELECT
    d.department_name,
    COUNT(p.project_id) AS total_projects,
    SUM(p.budget) AS total_project_budget
FROM hr.departments AS d
LEFT JOIN operations.projects AS p
    ON d.department_id = p.department_id
GROUP BY d.department_name;


-- Query 07: Project progress
SELECT
    p.project_name,
    COUNT(t.task_id) AS total_tasks,
    COUNT(t.task_id) FILTER (
        WHERE t.status = 'COMPLETED'
    ) AS completed_tasks,
    ROUND(
        100.0 * COUNT(t.task_id) FILTER (
            WHERE t.status = 'COMPLETED'
        ) / NULLIF(COUNT(t.task_id), 0),
        2
    ) AS completion_percentage
FROM operations.projects AS p
LEFT JOIN operations.tasks AS t
    ON p.project_id = t.project_id
GROUP BY p.project_id, p.project_name
ORDER BY completion_percentage DESC
LIMIT 20;


-- Query 08: Overdue tasks
SELECT
    task_id,
    task_title,
    priority,
    due_date,
    CURRENT_DATE - due_date AS overdue_days
FROM operations.tasks
WHERE due_date < CURRENT_DATE
AND status <> 'COMPLETED'
ORDER BY overdue_days DESC
LIMIT 20;


-- Query 09: Employee workload
SELECT
    e.employee_id,
    e.first_name,
    COUNT(t.task_id) AS assigned_tasks,
    SUM(t.estimated_hours) AS estimated_hours
FROM operations.tasks AS t
JOIN hr.employees AS e
    ON t.assigned_to = e.employee_id
WHERE t.status <> 'COMPLETED'
GROUP BY e.employee_id, e.first_name
ORDER BY assigned_tasks DESC
LIMIT 20;


-- Query 10: Task priority distribution
SELECT
    priority,
    status,
    COUNT(*) AS total_tasks
FROM operations.tasks
GROUP BY priority, status
ORDER BY priority, status;


-- Query 11: Project team size
SELECT
    p.project_name,
    COUNT(m.employee_id) AS team_size
FROM operations.projects AS p
LEFT JOIN operations.project_members AS m
    ON p.project_id = m.project_id
GROUP BY p.project_id, p.project_name
ORDER BY team_size DESC
LIMIT 20;


-- Query 12: Estimated vs actual hours
SELECT
    p.project_name,
    SUM(t.estimated_hours) AS estimated_hours,
    SUM(t.actual_hours) AS actual_hours,
    SUM(t.actual_hours)
        - SUM(t.estimated_hours) AS hours_variance
FROM operations.projects AS p
JOIN operations.tasks AS t
    ON p.project_id = t.project_id
WHERE t.status = 'COMPLETED'
GROUP BY p.project_id, p.project_name
ORDER BY hours_variance DESC
LIMIT 20;


-- Query 13: Company operations summary
SELECT
    (SELECT COUNT(*)
     FROM operations.projects) AS total_projects,

    (SELECT COUNT(*)
     FROM operations.tasks) AS total_tasks,

    (SELECT COUNT(*)
     FROM operations.tasks
     WHERE status = 'COMPLETED') AS completed_tasks,

    (SELECT COUNT(*)
     FROM hr.leave_requests
     WHERE status = 'PENDING') AS pending_leaves,

    (SELECT COUNT(*)
     FROM hr.attendance) AS attendance_records;
