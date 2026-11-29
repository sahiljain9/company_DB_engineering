CREATE TABLE hr.departments (

    department_id INTEGER
        GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    department_name VARCHAR(100)
        NOT NULL UNIQUE,

    location VARCHAR(100)
        NOT NULL,

    created_at TIMESTAMPTZ
        NOT NULL DEFAULT CURRENT_TIMESTAMP

);
