
-- Enterprise Business Analytics
-- Module: Aggregate Functions

-- Query 01: Total employees
SELECT COUNT(*) AS total_employees
FROM hr.employees;


-- Query 02: Total salary
SELECT SUM(salary) AS total_salary
FROM hr.employees;


-- Query 03: Average salary
SELECT ROUND(AVG(salary), 2) AS average_salary
FROM hr.employees;


-- Query 04: Salary range
SELECT
    MIN(salary) AS lowest_salary,
    MAX(salary) AS highest_salary
FROM hr.employees;


-- Query 05: Company overview
SELECT
    COUNT(*) AS total_employees,
    SUM(salary) AS total_salary,
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS lowest_salary,
    MAX(salary) AS highest_salary
FROM hr.employees;


-- Query 06: Department employee count
SELECT
    department_id,
    COUNT(*) AS total_employees
FROM hr.employees
GROUP BY department_id
ORDER BY department_id;


-- Query 07: Department salary analytics
SELECT
    department_id,
    SUM(salary) AS total_salary,
    ROUND(AVG(salary), 2) AS average_salary
FROM hr.employees
GROUP BY department_id
ORDER BY total_salary DESC;


-- Query 08: High-paying departments
SELECT
    department_id,
    ROUND(AVG(salary), 2) AS average_salary
FROM hr.employees
GROUP BY department_id
HAVING AVG(salary) > 75000;


-- Query 09: Employee status summary
SELECT
    is_active,
    COUNT(*) AS total_employees
FROM hr.employees
GROUP BY is_active;


-- Query 10: Active workforce analytics
SELECT
    department_id,
    COUNT(*) AS total_employees,
    ROUND(AVG(salary), 2) AS average_salary
FROM hr.employees
WHERE is_active = TRUE
GROUP BY department_id
HAVING AVG(salary) > 75000
ORDER BY average_salary DESC;


