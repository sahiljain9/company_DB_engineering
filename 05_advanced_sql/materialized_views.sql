
-- Enterprise Workforce & Business Analytics
-- Module: Materialized Views


-- Materialized View 01: Department salary report
CREATE MATERIALIZED VIEW IF NOT EXISTS
hr.department_salary_report AS
SELECT
    department_id,
    COUNT(*) AS total_employees,
    SUM(salary) AS total_salary,
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary
FROM hr.employees
GROUP BY department_id;


-- Unique index for concurrent refresh
CREATE UNIQUE INDEX IF NOT EXISTS
idx_department_salary_report
ON hr.department_salary_report(department_id);


-- Materialized View 02: Monthly workforce report
CREATE MATERIALIZED VIEW IF NOT EXISTS
hr.monthly_workforce_report AS
SELECT
    DATE_TRUNC('month', hire_date)::DATE AS hiring_month,
    department_id,
    COUNT(*) AS total_hires,
    ROUND(AVG(salary), 2) AS average_current_salary
FROM hr.employees
GROUP BY
    DATE_TRUNC('month', hire_date),
    department_id;


-- Composite unique index
CREATE UNIQUE INDEX IF NOT EXISTS
idx_monthly_workforce_report
ON hr.monthly_workforce_report(
    hiring_month,
    department_id
);


-- Refresh materialized views
REFRESH MATERIALIZED VIEW
hr.department_salary_report;

REFRESH MATERIALIZED VIEW
hr.monthly_workforce_report;


-- Verify concurrent refresh
REFRESH MATERIALIZED VIEW CONCURRENTLY
hr.department_salary_report;


-- Verify results
SELECT *
FROM hr.department_salary_report
ORDER BY department_id;

SELECT *
FROM hr.monthly_workforce_report
ORDER BY hiring_month DESC, department_id
LIMIT 20;
