-- Enterprise Workforce & Business Analytics
-- Module: Window Functions


-- Query 01: Company average salary
SELECT
    employee_id,
    first_name,
    salary,
    ROUND(AVG(salary) OVER(), 2) AS company_average
FROM hr.employees
ORDER BY employee_id
LIMIT 10;


-- Query 02: Department average salary
SELECT
    first_name,
    department_id,
    salary,
    ROUND(
        AVG(salary) OVER (
            PARTITION BY department_id
        ), 2
    ) AS department_average
FROM hr.employees
ORDER BY employee_id
LIMIT 10;


-- Query 03: Sequential employee ranking
SELECT
    first_name,
    salary,
    ROW_NUMBER() OVER (
        ORDER BY salary DESC, employee_id
    ) AS row_number
FROM hr.employees
ORDER BY row_number
LIMIT 10;


-- Query 04: Salary rank
SELECT
    first_name,
    salary,
    RANK() OVER (
        ORDER BY salary DESC
    ) AS salary_rank
FROM hr.employees
ORDER BY salary_rank, employee_id
LIMIT 10;


-- Query 05: Dense salary rank
SELECT
    first_name,
    salary,
    DENSE_RANK() OVER (
        ORDER BY salary DESC
    ) AS salary_rank
FROM hr.employees
ORDER BY salary_rank, employee_id
LIMIT 10;


-- Query 06: Compare ranking functions
SELECT
    first_name,
    salary,
    ROW_NUMBER() OVER (
        ORDER BY salary DESC, employee_id
    ) AS row_num,
    RANK() OVER (
        ORDER BY salary DESC
    ) AS salary_rank,
    DENSE_RANK() OVER (
        ORDER BY salary DESC
    ) AS dense_salary_rank
FROM hr.employees
ORDER BY row_num
LIMIT 20;


-- Query 07: Salary difference from department average
SELECT
    first_name,
    department_id,
    salary,
    ROUND(
        AVG(salary) OVER (
            PARTITION BY department_id
        ), 2
    ) AS department_average,
    ROUND(
        salary - AVG(salary) OVER (
            PARTITION BY department_id
        ), 2
    ) AS salary_difference
FROM hr.employees
ORDER BY employee_id
LIMIT 20;


-- Query 08: Department-wise salary ranking
SELECT
    first_name,
    department_id,
    salary,
    RANK() OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
    ) AS department_rank
FROM hr.employees
ORDER BY department_id, department_rank, employee_id
LIMIT 20;


-- Query 09: Top 3 employees per department
WITH ranked_employees AS (
    SELECT
        employee_id,
        first_name,
        department_id,
        salary,
        ROW_NUMBER() OVER (
            PARTITION BY department_id
            ORDER BY salary DESC, employee_id
        ) AS salary_rank
    FROM hr.employees
)
SELECT
    r.first_name,
    d.department_name,
    r.salary,
    r.salary_rank
FROM ranked_employees AS r
JOIN hr.departments AS d
    ON r.department_id = d.department_id
WHERE r.salary_rank <= 3
ORDER BY d.department_name, r.salary_rank;


-- Query 10: Employee salary contribution to department
SELECT
    first_name,
    department_id,
    salary,
    ROUND(
        salary * 100.0 /
        NULLIF(
            SUM(salary) OVER (
                PARTITION BY department_id
            ), 0
        ), 4
    ) AS salary_contribution_percentage
FROM hr.employees
ORDER BY employee_id
LIMIT 20;
