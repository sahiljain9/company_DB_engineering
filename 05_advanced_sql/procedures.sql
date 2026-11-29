
-- Enterprise Workforce & Business Analytics
-- Stored Procedures


-- Procedure 01: Individual salary increase
CREATE OR REPLACE PROCEDURE hr.increase_salary(
    p_employee_id INTEGER,
    p_percentage NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_percentage IS NULL
       OR p_percentage <= 0
       OR p_percentage > 100 THEN
        RAISE EXCEPTION 'Invalid salary increase';
    END IF;

    UPDATE hr.employees
    SET salary = ROUND(
        salary * (1 + p_percentage / 100), 2
    )
    WHERE employee_id = p_employee_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee not found';
    END IF;

    RAISE NOTICE 'Employee salary updated';
END;
$$;


-- Procedure 02: Department-wide salary increase
CREATE OR REPLACE PROCEDURE hr.department_salary_increase(
    p_department_id INTEGER,
    p_percentage NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    affected_employees INTEGER;
BEGIN
    IF p_percentage IS NULL
       OR p_percentage <= 0
       OR p_percentage > 100 THEN
        RAISE EXCEPTION 'Invalid salary increase';
    END IF;

    UPDATE hr.employees
    SET salary = ROUND(
        salary * (1 + p_percentage / 100), 2
    )
    WHERE department_id = p_department_id
      AND is_active = TRUE;

    GET DIAGNOSTICS
        affected_employees = ROW_COUNT;

    RAISE NOTICE
        'Updated % employees',
        affected_employees;
END;
$$;


-- Procedure 03: Employee status management
CREATE OR REPLACE PROCEDURE hr.set_employee_status(
    p_employee_id INTEGER,
    p_is_active BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_is_active IS NULL THEN
        RAISE EXCEPTION 'Invalid employee status';
    END IF;

    UPDATE hr.employees
    SET is_active = p_is_active
    WHERE employee_id = p_employee_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee not found';
    END IF;

    RAISE NOTICE 'Employee status updated';
END;
$$;
