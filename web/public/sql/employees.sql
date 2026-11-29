
-- Employee master table

CREATE TABLE hr.employees (

    employee_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    first_name VARCHAR(50) NOT NULL,

    last_name VARCHAR(50) NOT NULL,

    email VARCHAR(255) NOT NULL UNIQUE,

    job_title VARCHAR(100) NOT NULL,

    salary NUMERIC(12,2) NOT NULL
        CHECK (salary >= 0),

    hire_date DATE NOT NULL,

    department_id INTEGER NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id)
        REFERENCES hr.departments(department_id)
        ON DELETE RESTRICT

);

