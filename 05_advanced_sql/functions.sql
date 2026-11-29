
-- Enterprise Workforce & Business Analytics
-- User-defined Functions


-- Function 01: Monthly salary
CREATE OR REPLACE FUNCTION hr.monthly_salary(
    p_annual_salary NUMERIC
)
RETURNS NUMERIC
LANGUAGE SQL
IMMUTABLE
STRICT
AS $$
    SELECT ROUND(p_annual_salary / 12, 2);
$$;


-- Function 02: Annual bonus
CREATE OR REPLACE FUNCTION hr.calculate_bonus(
    p_salary NUMERIC,
    p_percentage NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_salary < 0
       OR p_percentage < 0
       OR p_percentage > 100 THEN
        RAISE EXCEPTION 'Invalid bonus parameters';
    END IF;

    RETURN ROUND(
        p_salary * p_percentage / 100, 2
    );
END;
$$;


-- Function 03: Salary classification
CREATE OR REPLACE FUNCTION hr.salary_category(
    p_salary NUMERIC
)
RETURNS TEXT
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_salary < 50000 THEN
        RETURN 'Junior Salary Band';

    ELSIF p_salary < 90000 THEN
        RETURN 'Mid Salary Band';

    ELSE
        RETURN 'Senior Salary Band';
    END IF;
END;
$$;


-- Function 04: Department average salary
CREATE OR REPLACE FUNCTION hr.department_average_salary(
    p_department_id INTEGER
)
RETURNS NUMERIC
LANGUAGE SQL
STABLE
AS $$
    SELECT ROUND(AVG(salary), 2)
    FROM hr.employees
    WHERE department_id = p_department_id;
$$;


-- Function 05: Employee experience
CREATE OR REPLACE FUNCTION hr.employee_experience(
    p_hire_date DATE
)
RETURNS INTEGER
LANGUAGE SQL
STABLE
STRICT
AS $$
    SELECT EXTRACT(
        YEAR FROM AGE(CURRENT_DATE, p_hire_date)
    )::INTEGER;
$$;


-- Verify functions
SELECT hr.monthly_salary(60000);

SELECT hr.calculate_bonus(60000, 10);

SELECT hr.salary_category(75000);

SELECT hr.department_average_salary(1);

SELECT hr.employee_experience(DATE '2020-01-01');


-- Apply functions to employee records
SELECT
    employee_id,
    first_name,
    salary,
    hr.monthly_salary(salary) AS monthly_salary,
    hr.calculate_bonus(salary, 10) AS annual_bonus,
    hr.salary_category(salary) AS salary_band,
    hr.employee_experience(hire_date) AS experience_years
FROM hr.employees
ORDER BY employee_id
LIMIT 10;
