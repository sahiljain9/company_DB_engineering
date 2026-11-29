-- Enterprise Workforce & Business Analytics
-- Module: SQL Subqueries


-- Query 01: Employees earning above company average
SELECT first_name, salary
FROM hr.employees
WHERE salary > (
    SELECT AVG(salary)
    FROM hr.employees
);


-- Query 02: Highest-paid employees
SELECT employee_id, first_name, salary
FROM hr.employees
WHERE salary = (
    SELECT MAX(salary)
    FROM hr.employees
);


-- Query 03: Lowest-paid employees
SELECT employee_id, first_name, salary
FROM hr.employees
WHERE salary = (
    SELECT MIN(salary)
    FROM hr.employees
);


-- Query 04: Employees working in Dublin departments
SELECT first_name, salary, department_id
FROM hr.employees
WHERE department_id IN (
    SELECT department_id
    FROM hr.departments
    WHERE location = 'Dublin'
);


-- Query 05: Employees outside Dublin departments
SELECT first_name, department_id
FROM hr.employees
WHERE department_id NOT IN (
    SELECT department_id
    FROM hr.departments
    WHERE location = 'Dublin'
);


-- Query 06: Above department average salary
SELECT
    e.employee_id,
    e.first_name,
    e.department_id,
    e.salary
FROM hr.employees AS e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM hr.employees AS e2
    WHERE e2.department_id = e.department_id
);


-- Query 07: Departments with active employees
SELECT d.department_id, d.department_name
FROM hr.departments AS d
WHERE EXISTS (
    SELECT 1
    FROM hr.employees AS e
    WHERE e.department_id = d.department_id
    AND e.is_active = TRUE
);


-- Query 08: Departments without employees
SELECT d.department_id, d.department_name
FROM hr.departments AS d
WHERE NOT EXISTS (
    SELECT 1
    FROM hr.employees AS e
    WHERE e.department_id = d.department_id
);


-- Query 09: Derived table
SELECT department_id, average_salary
FROM (
    SELECT
        department_id,
        ROUND(AVG(salary), 2) AS average_salary
    FROM hr.employees
    GROUP BY department_id
) AS department_summary
WHERE average_salary > 75000;


-- Query 10: Second highest distinct salary
SELECT MAX(salary) AS second_highest_salary
FROM hr.employees
WHERE salary < (
    SELECT MAX(salary)
    FROM hr.employees
);
