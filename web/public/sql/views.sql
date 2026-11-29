
-- Enterprise Workforce & Business Analytics
-- Module: Database Views


-- View 01: Complete employee details
CREATE OR REPLACE VIEW hr.employee_details AS
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.email,
    e.job_title,
    e.salary,
    e.hire_date,
    e.is_active,
    d.department_name,
    d.location
FROM hr.employees AS e
JOIN hr.departments AS d
    ON e.department_id = d.department_id;


-- View 02: Active employees
CREATE OR REPLACE VIEW hr.active_employees AS
SELECT
    employee_id,
    first_name,
    last_name,
    job_title,
    department_id
FROM hr.employees
WHERE is_active = TRUE;


-- View 03: Employee directory
CREATE OR REPLACE VIEW hr.employee_directory AS
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.job_title,
    d.department_name
FROM hr.employees AS e
JOIN hr.departments AS d
    ON e.department_id = d.department_id;


-- View 04: Department analytics
CREATE OR REPLACE VIEW hr.department_analytics AS
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS total_employees,
    COUNT(e.employee_id) FILTER (
        WHERE e.is_active = TRUE
    ) AS active_employees,
    ROUND(AVG(e.salary), 2) AS average_salary,
    COALESCE(SUM(e.salary), 0) AS total_salary,
    MIN(e.salary) AS minimum_salary,
    MAX(e.salary) AS maximum_salary
FROM hr.departments AS d
LEFT JOIN hr.employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;


-- View 05: Company-wide analytics
CREATE OR REPLACE VIEW hr.company_analytics AS
SELECT
    COUNT(*) AS total_employees,
    COUNT(*) FILTER (
        WHERE is_active = TRUE
    ) AS active_employees,
    COUNT(*) FILTER (
        WHERE is_active = FALSE
    ) AS inactive_employees,
    COUNT(DISTINCT department_id) AS occupied_departments,
    ROUND(AVG(salary), 2) AS average_salary,
    COALESCE(SUM(salary), 0) AS total_salary
FROM hr.employees;


-- View 06: Monthly hiring analytics
CREATE OR REPLACE VIEW hr.monthly_hiring_report AS
SELECT
    DATE_TRUNC('month', hire_date)::DATE AS hiring_month,
    COUNT(*) AS total_hires
FROM hr.employees
GROUP BY DATE_TRUNC('month', hire_date);


-- Verify views
SELECT * FROM hr.employee_details LIMIT 5;

SELECT * FROM hr.active_employees LIMIT 5;

SELECT * FROM hr.employee_directory LIMIT 5;

SELECT * FROM hr.department_analytics;

SELECT * FROM hr.company_analytics;

SELECT *
FROM hr.monthly_hiring_report
ORDER BY hiring_month DESC
LIMIT 12;
