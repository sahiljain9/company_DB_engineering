-- Query 01: Retrieve all departments

SELECT *
FROM hr.departments;


-- Query 02: Retrieve selected columns

SELECT department_name, location
FROM hr.departments;


-- Query 03: Filter departments by location

SELECT *
FROM hr.departments
WHERE location = 'Dublin';


-- Query 04: Comparison operator

SELECT *
FROM hr.departments
WHERE department_id > 3;


-- Query 05: AND operator

SELECT *
FROM hr.departments
WHERE location = 'Dublin'
AND department_id > 1;


-- Query 06: OR operator

SELECT *
FROM hr.departments
WHERE location = 'Dublin'
OR location = 'London';


-- Query 07: NOT operator

SELECT *
FROM hr.departments
WHERE NOT location = 'Dublin';


-- Query 08: IN operator

SELECT *
FROM hr.departments
WHERE location IN ('Dublin', 'London');


-- Query 09: BETWEEN operator

SELECT *
FROM hr.departments
WHERE department_id BETWEEN 2 AND 4;


-- Query 10: Pattern matching

SELECT *
FROM hr.departments
WHERE department_name LIKE 'D%';


-- Query 11: Case-insensitive pattern matching

SELECT *
FROM hr.departments
WHERE department_name ILIKE '%science%';


-- Query 12: Ascending sorting

SELECT *
FROM hr.departments
ORDER BY department_name ASC;


-- Query 13: Descending sorting

SELECT *
FROM hr.departments
ORDER BY department_name DESC;


-- Query 14: Limit results

SELECT *
FROM hr.departments
ORDER BY department_id DESC
LIMIT 3;
