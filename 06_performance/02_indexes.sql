
-- Enterprise Workforce & Business Analytics
-- Module: Database Indexes


-- Index 01: B-Tree salary index
CREATE INDEX IF NOT EXISTS idx_employees_salary
ON hr.employees(salary);


-- Index 02: Composite department and salary index
CREATE INDEX IF NOT EXISTS
idx_employees_department_salary
ON hr.employees(department_id, salary DESC);


-- Index 03: Partial index for inactive employees
CREATE INDEX IF NOT EXISTS idx_employees_inactive
ON hr.employees(department_id)
WHERE is_active = FALSE;


-- Index 04: Covering index for hiring analytics
CREATE INDEX IF NOT EXISTS
idx_employees_hire_date_covering
ON hr.employees(hire_date)
INCLUDE (first_name, salary);


-- Update optimizer statistics
ANALYZE hr.employees;


-- Inspect employee indexes
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'hr'
AND tablename = 'employees'
ORDER BY indexname;


-- Inspect index storage sizes
SELECT
    indexrelname AS index_name,
    pg_size_pretty(
        pg_relation_size(indexrelid)
    ) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'hr'
AND relname = 'employees'
ORDER BY pg_relation_size(indexrelid) DESC;
