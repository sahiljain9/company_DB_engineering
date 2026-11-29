
-- Enterprise Workforce & Business Analytics
-- Module: SQL JOINs

-- Query 01: INNER JOIN
SELECT
    e.employee_id,
    e.first_name,
    e.salary,
    d.department_name
FROM hr.employees AS e
INNER JOIN hr.departments AS d
    ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 10;


-- Query 02: LEFT JOIN
SELECT
    d.department_name,
    e.first_name
FROM hr.departments AS d
LEFT JOIN hr.employees AS e
    ON d.department_id = e.department_id
LIMIT 10;


-- Query 03: RIGHT JOIN
SELECT
    e.first_name,
    d.department_name
FROM hr.employees AS e
RIGHT JOIN hr.departments AS d
    ON e.department_id = d.department_id
LIMIT 10;


-- Query 04: FULL OUTER JOIN
SELECT
    e.first_name,
    d.department_name
FROM hr.employees AS e
FULL OUTER JOIN hr.departments AS d
    ON e.department_id = d.department_id
LIMIT 10;


-- Query 05: CROSS JOIN
SELECT
    e.first_name,
    d.department_name
FROM hr.employees AS e
CROSS JOIN hr.departments AS d
LIMIT 20;


-- Query 06: SELF JOIN
SELECT
    e1.first_name AS employee_one,
    e2.first_name AS employee_two,
    e1.department_id
FROM hr.employees AS e1
INNER JOIN hr.employees AS e2
    ON e1.department_id = e2.department_id
    AND e1.employee_id < e2.employee_id
WHERE e1.employee_id = 1
LIMIT 10;


-- Query 07: Department headcount
SELECT
    d.department_name,
    COUNT(e.employee_id) AS total_employees
FROM hr.departments AS d
LEFT JOIN hr.employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_employees DESC;


-- Query 08: Department average salary
SELECT
    d.department_name,
    ROUND(AVG(e.salary), 2) AS average_salary
FROM hr.departments AS d
INNER JOIN hr.employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY average_salary DESC;


-- Query 09: Department salary expenditure
SELECT
    d.department_name,
    COUNT(e.employee_id) AS total_employees,
    SUM(e.salary) AS total_salary,
    ROUND(AVG(e.salary), 2) AS average_salary
FROM hr.departments AS d
INNER JOIN hr.employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_salary DESC;


-- Query 10: Departments without employees
SELECT
    d.department_id,
    d.department_name
FROM hr.departments AS d
LEFT JOIN hr.employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

