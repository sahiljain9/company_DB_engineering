
-- Enterprise Workforce & Business Analytics
-- Database Permissions

BEGIN;


-- Remove unnecessary public access
REVOKE ALL ON SCHEMA hr FROM PUBLIC;
REVOKE ALL ON SCHEMA audit FROM PUBLIC;

REVOKE ALL ON ALL TABLES
IN SCHEMA hr FROM PUBLIC;

REVOKE ALL ON ALL TABLES
IN SCHEMA audit FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES
IN SCHEMA hr FROM PUBLIC;

REVOKE ALL ON ALL SEQUENCES
IN SCHEMA audit FROM PUBLIC;

REVOKE EXECUTE ON ALL ROUTINES
IN SCHEMA hr FROM PUBLIC;

REVOKE EXECUTE ON ALL ROUTINES
IN SCHEMA audit FROM PUBLIC;


-- Prevent default public routine execution
-- for future routines created by this owner
ALTER DEFAULT PRIVILEGES
REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;


-- Allow schema access
GRANT USAGE ON SCHEMA hr TO
    company_hr_manager,
    company_finance_manager,
    company_data_analyst,
    company_employee;


-- Employee directory: all roles
GRANT SELECT ON hr.employee_directory TO
    company_hr_manager,
    company_finance_manager,
    company_data_analyst,
    company_employee;


-- HR Manager permissions
GRANT SELECT ON
    hr.employees,
    hr.departments,
    hr.salary_history,
    hr.employee_details,
    hr.active_employees
TO company_hr_manager;

GRANT UPDATE (salary, is_active)
ON hr.employees
TO company_hr_manager;


-- Finance Manager permissions
GRANT SELECT ON
    hr.salary_history,
    hr.departments
TO company_finance_manager;

GRANT SELECT (
    employee_id,
    first_name,
    last_name,
    salary,
    department_id
)
ON hr.employees
TO company_finance_manager;


-- Analytics permissions
GRANT SELECT ON
    hr.department_analytics,
    hr.company_analytics,
    hr.monthly_hiring_report,
    hr.department_salary_report,
    hr.monthly_workforce_report
TO
    company_hr_manager,
    company_finance_manager,
    company_data_analyst;


-- Approved business functions
GRANT EXECUTE ON FUNCTION
    hr.monthly_salary(NUMERIC),
    hr.calculate_bonus(NUMERIC, NUMERIC),
    hr.salary_category(NUMERIC),
    hr.employee_experience(DATE)
TO
    company_hr_manager,
    company_finance_manager,
    company_data_analyst;


-- HR-only stored procedures
GRANT EXECUTE ON PROCEDURE
    hr.increase_salary(INTEGER, NUMERIC),
    hr.department_salary_increase(INTEGER, NUMERIC),
    hr.set_employee_status(INTEGER, BOOLEAN)
TO company_hr_manager;


-- Allow triggers to write protected history
-- without granting direct INSERT access to HR

ALTER FUNCTION hr.record_salary_change()
SECURITY DEFINER;

ALTER FUNCTION hr.record_salary_change()
SET search_path = pg_catalog, pg_temp;


ALTER FUNCTION audit.log_employee_activity()
SECURITY DEFINER;

ALTER FUNCTION audit.log_employee_activity()
SET search_path = pg_catalog, pg_temp;


COMMIT;
