
-- Enterprise Workforce & Business Analytics
-- Module: Performance Benchmark
-- Phase 01: Before adding custom indexes

ANALYZE hr.employees;


-- Benchmark 01: Selective salary search
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM hr.employees
WHERE salary > 119900;


-- Benchmark 02: Top employees by department
EXPLAIN (ANALYZE, BUFFERS)
SELECT first_name, salary
FROM hr.employees
WHERE department_id = 1
ORDER BY salary DESC
LIMIT 10;


-- Benchmark 03: Inactive employees
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM hr.employees
WHERE is_active = FALSE
AND department_id = 1;


-- Benchmark 04: Recent hires
EXPLAIN (ANALYZE, BUFFERS)
SELECT hire_date, first_name, salary
FROM hr.employees
WHERE hire_date >= DATE '2026-01-01';


-- Benchmark 05: Normal view
EXPLAIN (ANALYZE, BUFFERS)
SELECT department_id, total_employees,
       total_salary, average_salary
FROM hr.department_analytics;


-- Benchmark 06: Materialized view
EXPLAIN (ANALYZE, BUFFERS)
SELECT department_id, total_employees,
       total_salary, average_salary
FROM hr.department_salary_report;
