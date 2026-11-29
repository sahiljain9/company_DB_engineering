-- Enterprise Workforce & Business Analytics
-- Module: Common Table Expressions


-- Query 01: Employees above company average
WITH company_average AS (
    SELECT AVG(salary) AS avg_salary
    FROM hr.employees
)
SELECT first_name, salary
FROM hr.employees
WHERE salary > (
    SELECT avg_salary FROM company_average
);


-- Query 02: Active employees
WITH active_employees AS (
    SELECT *
    FROM hr.employees
    WHERE is_active = TRUE
)
SELECT COUNT(*) AS active_count
FROM active_employees;


-- Query 03: Department headcount and salary
WITH department_summary AS (
    SELECT
        department_id,
        COUNT(*) AS total_employees,
        AVG(salary) AS average_salary
    FROM hr.employees
    GROUP BY department_id
)
SELECT
    d.department_name,
    ds.total_employees,
    ROUND(ds.average_salary, 2) AS average_salary
FROM department_summary AS ds
JOIN hr.departments AS d
    ON ds.department_id = d.department_id
ORDER BY average_salary DESC;


-- Query 04: Multiple CTEs
WITH company_summary AS (
    SELECT AVG(salary) AS company_avg
    FROM hr.employees
),
department_summary AS (
    SELECT
        department_id,
        AVG(salary) AS department_avg
    FROM hr.employees
    GROUP BY department_id
)
SELECT
    d.department_name,
    ROUND(ds.department_avg, 2) AS department_avg,
    ROUND(cs.company_avg, 2) AS company_avg,
    ROUND(ds.department_avg - cs.company_avg, 2)
        AS salary_difference
FROM department_summary AS ds
JOIN hr.departments AS d
    ON ds.department_id = d.department_id
CROSS JOIN company_summary AS cs
ORDER BY salary_difference DESC;


-- Query 05: Chained CTEs
WITH active_employees AS (
    SELECT *
    FROM hr.employees
    WHERE is_active = TRUE
),
department_summary AS (
    SELECT
        department_id,
        COUNT(*) AS active_count,
        AVG(salary) AS average_salary
    FROM active_employees
    GROUP BY department_id
),
high_paying_departments AS (
    SELECT *
    FROM department_summary
    WHERE average_salary > 75000
)
SELECT *
FROM high_paying_departments;


-- Query 06: Department salary expenditure
WITH department_cost AS (
    SELECT
        department_id,
        SUM(salary) AS total_salary
    FROM hr.employees
    GROUP BY department_id
)
SELECT
    d.department_name,
    dc.total_salary
FROM department_cost AS dc
JOIN hr.departments AS d
    ON dc.department_id = d.department_id
ORDER BY dc.total_salary DESC;


-- Query 07: Employee salary classification
WITH salary_classification AS (
    SELECT
        employee_id,
        CASE
            WHEN salary >= 100000 THEN 'High'
            WHEN salary >= 60000 THEN 'Medium'
            ELSE 'Low'
        END AS salary_band
    FROM hr.employees
)
SELECT salary_band, COUNT(*) AS employee_count
FROM salary_classification
GROUP BY salary_band
ORDER BY employee_count DESC;


-- Query 08: Department workforce percentage
WITH company_count AS (
    SELECT COUNT(*) AS total
    FROM hr.employees
),
department_count AS (
    SELECT
        department_id,
        COUNT(*) AS total
    FROM hr.employees
    GROUP BY department_id
)
SELECT
    d.department_name,
    dc.total AS employees,
    ROUND(
        dc.total * 100.0 / NULLIF(cc.total, 0),
        2
    ) AS workforce_percentage
FROM department_count AS dc
JOIN hr.departments AS d
    ON dc.department_id = d.department_id
CROSS JOIN company_count AS cc;


-- Query 09: Recursive number generation
WITH RECURSIVE numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM numbers
    WHERE n < 10
)
SELECT *
FROM numbers
ORDER BY n;


-- Query 10: Recursive organization hierarchy
WITH RECURSIVE organization AS (
    SELECT *
    FROM (
        VALUES
            (1, 'CEO', NULL::INTEGER),
            (2, 'Engineering Head', 1),
            (3, 'Finance Head', 1),
            (4, 'Developer', 2),
            (5, 'AI Engineer', 2),
            (6, 'Accountant', 3),
            (7, 'Analyst', 3)
    ) AS t(id, employee_name, manager_id)
),
hierarchy AS (
    SELECT
        id,
        employee_name,
        manager_id,
        1 AS level
    FROM organization
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        o.id,
        o.employee_name,
        o.manager_id,
        h.level + 1
    FROM organization AS o
    JOIN hierarchy AS h
        ON o.manager_id = h.id
)
SELECT *
FROM hierarchy
ORDER BY level, id;
