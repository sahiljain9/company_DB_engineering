
-- Enterprise Workforce & Business Analytics
-- Module: Transaction Isolation Levels


-- Check default isolation level
SHOW transaction_isolation;


-- Example 01: Read Uncommitted
BEGIN TRANSACTION
ISOLATION LEVEL READ UNCOMMITTED;

SHOW transaction_isolation;

SELECT COUNT(*)
FROM hr.employees;

COMMIT;


-- Example 02: Read Committed
BEGIN TRANSACTION
ISOLATION LEVEL READ COMMITTED;

SHOW transaction_isolation;

SELECT COUNT(*)
FROM hr.employees;

COMMIT;


-- Example 03: Repeatable Read
BEGIN TRANSACTION
ISOLATION LEVEL REPEATABLE READ;

SHOW transaction_isolation;

SELECT AVG(salary)
FROM hr.employees;

COMMIT;


-- Example 04: Serializable
BEGIN TRANSACTION
ISOLATION LEVEL SERIALIZABLE;

SHOW transaction_isolation;

SELECT SUM(salary)
FROM hr.employees;

COMMIT;


-- Example 05: Transaction settings
BEGIN TRANSACTION READ ONLY;

SHOW transaction_read_only;

SHOW transaction_isolation;

COMMIT;
