
-- Enterprise Workforce & Business Analytics
-- Module: Advanced Window Functions


-- Query 01: Previous salary using LAG
SELECT
    employee_id,
    first_name,
    salary,
    LAG(salary) OVER (
        ORDER BY salary, employee_id
    ) AS previous_salary
FROM hr.employees
ORDER BY salary, employee_id
LIMIT 20;


-- Query 02: Next salary using LEAD
SELECT
    employee_id,
    first_name,
    salary,
    LEAD(salary) OVER (
        ORDER BY salary, employee_id
    ) AS next_salary
FROM hr.employees
ORDER BY salary, employee_id
LIMIT 20;


-- Query 03: Salary difference using LAG
SELECT
    first_name,
    salary,
    salary - LAG(salary) OVER (
        ORDER BY salary, employee_id
    ) AS salary_difference
FROM hr.employees
ORDER BY salary, employee_id
LIMIT 20;


-- Query 04: Salary quartiles
SELECT
    first_name,
    salary,
    NTILE(4) OVER (
        ORDER BY salary DESC, employee_id
    ) AS salary_quartile
FROM hr.employees
ORDER BY salary DESC, employee_id
LIMIT 20;


-- Query 05: Salary quartile summary
WITH salary_groups AS (
    SELECT
        salary,
        NTILE(4) OVER (
            ORDER BY salary DESC, employee_id
        ) AS quartile
    FROM hr.employees
)
SELECT
    quartile,
    COUNT(*) AS employee_count,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary,
    ROUND(AVG(salary), 2) AS average_salary
FROM salary_groups
GROUP BY quartile
ORDER BY quartile;


-- Query 06: Highest department salary
SELECT
    first_name,
    department_id,
    salary,
    FIRST_VALUE(salary) OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
    ) AS highest_department_salary
FROM hr.employees
ORDER BY department_id, salary DESC, employee_id
LIMIT 20;


-- Query 07: Lowest department salary
SELECT
    first_name,
    department_id,
    salary,
    LAST_VALUE(salary) OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS lowest_department_salary
FROM hr.employees
ORDER BY department_id, salary DESC, employee_id
LIMIT 20;


-- Query 08: Running salary total
SELECT
    employee_id,
    salary,
    SUM(salary) OVER (
        ORDER BY employee_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_total
FROM hr.employees
ORDER BY employee_id
LIMIT 20;


-- Query 09: Three-row moving average
SELECT
    employee_id,
    salary,
    ROUND(
        AVG(salary) OVER (
            ORDER BY employee_id
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS moving_average
FROM hr.employees
ORDER BY employee_id
LIMIT 20;


-- Query 10: Department running salary total
SELECT
    employee_id,
    department_id,
    salary,
    SUM(salary) OVER (
        PARTITION BY department_id
        ORDER BY employee_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS department_running_total
FROM hr.employees
ORDER BY department_id, employee_id
LIMIT 20;


-- Query 11: Salary percentile ranking
SELECT
    first_name,
    salary,
    ROUND(
        (PERCENT_RANK() OVER (
            ORDER BY salary
        ) * 100)::NUMERIC, 2
    ) AS salary_percentile_rank
FROM hr.employees
ORDER BY salary DESC, employee_id
LIMIT 20;


-- Query 12: Monthly hiring trend
WITH monthly_hires AS (
    SELECT
        DATE_TRUNC('month', hire_date)::DATE AS month,
        COUNT(*) AS total_hires
    FROM hr.employees
    GROUP BY DATE_TRUNC('month', hire_date)
),
monthly_comparison AS (
    SELECT
        month,
        total_hires,
        LAG(total_hires) OVER (
            ORDER BY month
        ) AS previous_month_hires
    FROM monthly_hires
)
SELECT
    month,
    total_hires,
    previous_month_hires,
    total_hires - previous_month_hires AS hiring_change,
    ROUND(
        (total_hires - previous_month_hires) * 100.0
        / NULLIF(previous_month_hires, 0),
        2
    ) AS growth_percentage
FROM monthly_comparison
ORDER BY month;
