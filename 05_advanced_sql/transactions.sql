
-- Enterprise Workforce & Business Analytics
-- Module: Database Transactions


-- Example 01: Original employee salary
SELECT employee_id, first_name, salary
FROM hr.employees
WHERE employee_id = 1;


-- Example 02: Basic transaction and rollback
BEGIN;

UPDATE hr.employees
SET salary = salary + 5000
WHERE employee_id = 1;

SELECT employee_id, salary
FROM hr.employees
WHERE employee_id = 1;

ROLLBACK;


-- Verify original salary restored
SELECT employee_id, salary
FROM hr.employees
WHERE employee_id = 1;


-- Example 03: Savepoint
BEGIN;

UPDATE hr.employees
SET salary = salary + 5000
WHERE employee_id = 1;

SAVEPOINT first_update;

UPDATE hr.employees
SET salary = salary + 10000
WHERE employee_id = 2;

SELECT employee_id, salary
FROM hr.employees
WHERE employee_id IN (1, 2)
ORDER BY employee_id;

ROLLBACK TO SAVEPOINT first_update;

SELECT employee_id, salary
FROM hr.employees
WHERE employee_id IN (1, 2)
ORDER BY employee_id;

RELEASE SAVEPOINT first_update;

-- Preserve original seed data
ROLLBACK;


-- Example 04: Row-level locking
BEGIN;

SELECT employee_id, salary
FROM hr.employees
WHERE employee_id = 1
FOR UPDATE;

UPDATE hr.employees
SET salary = salary + 1000
WHERE employee_id = 1;

ROLLBACK;


-- Example 05: Read-only transaction
BEGIN TRANSACTION READ ONLY;

SELECT COUNT(*) AS total_employees
FROM hr.employees;

COMMIT;
