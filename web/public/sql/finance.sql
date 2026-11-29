
-- Enterprise Workforce & Business Analytics
-- Finance and Payroll Module

CREATE SCHEMA IF NOT EXISTS finance;


-- Table 01: Salary components
CREATE TABLE finance.salary_components (
    component_id INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    component_name VARCHAR(100) NOT NULL UNIQUE,
    component_type VARCHAR(20) NOT NULL
        CHECK (component_type IN ('EARNING', 'DEDUCTION'))
);


-- Table 02: Employee bonuses
CREATE TABLE finance.bonuses (
    bonus_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),
    bonus_amount NUMERIC(12,2) NOT NULL
        CHECK (bonus_amount > 0),
    bonus_date DATE NOT NULL,
    reason VARCHAR(255) NOT NULL
);


-- Table 03: Employee deductions
CREATE TABLE finance.deductions (
    deduction_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,
    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),
    component_id INTEGER NOT NULL
        REFERENCES finance.salary_components(component_id),
    amount NUMERIC(12,2) NOT NULL
        CHECK (amount > 0),
    deduction_date DATE NOT NULL
);


-- Table 04: Monthly payroll
CREATE TABLE finance.payroll (
    payroll_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    pay_month DATE NOT NULL
        CHECK (EXTRACT(DAY FROM pay_month) = 1),

    basic_salary NUMERIC(12,2) NOT NULL
        CHECK (basic_salary >= 0),

    bonus NUMERIC(12,2) NOT NULL DEFAULT 0
        CHECK (bonus >= 0),

    deductions NUMERIC(12,2) NOT NULL DEFAULT 0
        CHECK (deductions >= 0),

    gross_salary NUMERIC(12,2)
        GENERATED ALWAYS AS (
            basic_salary + bonus
        ) STORED,

    net_salary NUMERIC(12,2)
        GENERATED ALWAYS AS (
            basic_salary + bonus - deductions
        ) STORED,

    payment_status VARCHAR(20) NOT NULL
        DEFAULT 'PENDING'
        CHECK (
            payment_status IN (
                'PENDING', 'PAID', 'FAILED'
            )
        ),

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    UNIQUE (employee_id, pay_month),

    CHECK (deductions <= basic_salary + bonus)
);


-- Table 05: Department budgets
CREATE TABLE finance.department_budgets (
    budget_id INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    department_id INTEGER NOT NULL
        REFERENCES hr.departments(department_id),

    financial_year INTEGER NOT NULL
        CHECK (financial_year >= 2000),

    allocated_budget NUMERIC(16,2) NOT NULL
        CHECK (allocated_budget > 0),

    UNIQUE (department_id, financial_year)
);


-- Table 06: Business expenses
CREATE TABLE finance.expenses (
    expense_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    department_id INTEGER NOT NULL
        REFERENCES hr.departments(department_id),

    expense_category VARCHAR(100) NOT NULL,

    amount NUMERIC(12,2) NOT NULL
        CHECK (amount > 0),

    expense_date DATE NOT NULL,

    description TEXT,

    status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (
            status IN (
                'PENDING', 'APPROVED', 'REJECTED'
            )
        )
);


-- Performance indexes

CREATE INDEX idx_payroll_month
ON finance.payroll(pay_month);

CREATE INDEX idx_bonuses_employee_date
ON finance.bonuses(employee_id, bonus_date);

CREATE INDEX idx_deductions_employee_date
ON finance.deductions(employee_id, deduction_date);

CREATE INDEX idx_expenses_department_date
ON finance.expenses(department_id, expense_date);
