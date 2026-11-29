
-- Enterprise Workforce & Business Analytics
-- Employee Salary History

CREATE TABLE IF NOT EXISTS hr.salary_history (
    history_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    employee_id INTEGER NOT NULL,

    old_salary NUMERIC(12, 2) NOT NULL
        CHECK (old_salary >= 0),

    new_salary NUMERIC(12, 2) NOT NULL
        CHECK (new_salary >= 0),

    changed_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    changed_by TEXT NOT NULL
        DEFAULT CURRENT_USER,

    CONSTRAINT fk_salary_history_employee
        FOREIGN KEY (employee_id)
        REFERENCES hr.employees(employee_id)
        ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS
idx_salary_history_employee
ON hr.salary_history(employee_id, changed_at DESC);
