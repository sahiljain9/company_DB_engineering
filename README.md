# Enterprise Workforce & Business Analytics Database

A database engineering portfolio project built from
scratch using PostgreSQL and advanced SQL.

## Current Features

- Relational database design
- Schema-based organization
- Department management
- Primary key and unique constraints
- Automatic identity generation
- Synthetic company data
- Basic SQL query library

## Technology Stack

- PostgreSQL 18
- SQL
- Git
- GitHub

## Upcoming Features

- Employee and payroll management
- Joins and subqueries
- Common table expressions
- Window functions
- Indexing and query optimization
- Transactions and ACID
- Database security
- Automated SQL testing

## Planned Live Demo

- React and TypeScript
- PGlite browser database
- Interactive SQL playground
- GitHub Actions CI/CD
- GitHub Pages deployment

## Project Status

Under active development.

## HR Database Module

The HR module implements a relational workforce database
with synthetic employee records.

### Database Features

- Department and employee master tables
- 10,000 synthetic employee records
- Primary and foreign key constraints
- Unique email validation
- Salary validation using CHECK constraints
- Referential integrity
- Department deletion protection

### SQL Analytics

- Basic filtering and sorting
- Aggregate functions
- GROUP BY and HAVING
- INNER JOIN
- LEFT JOIN
- RIGHT JOIN
- FULL OUTER JOIN
- CROSS JOIN
- SELF JOIN

### Automated Testing

The GitHub Actions CI pipeline provisions a fresh
PostgreSQL 18 instance, initializes the database,
generates seed data and executes automated SQL tests.

The test suite covers department validation, employee
validation, constraints and referential integrity.
