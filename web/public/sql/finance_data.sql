
-- Finance Synthetic Data

BEGIN;


-- Salary components
INSERT INTO finance.salary_components (
    component_name,
    component_type
)
VALUES
    ('Basic Salary', 'EARNING'),
    ('Performance Bonus', 'EARNING'),
    ('Overtime', 'EARNING'),
    ('Income Tax', 'DEDUCTION'),
    ('Pension', 'DEDUCTION'),
    ('Insurance', 'DEDUCTION');


-- 2,000 employee bonuses
INSERT INTO finance.bonuses (
    employee_id,
    bonus_amount,
    bonus_date,
    reason
)
SELECT
    employee_id,
    ROUND((500 + RANDOM() * 4500)::NUMERIC, 2),
    DATE '2026-06-15',
    'Performance Bonus'
FROM hr.employees
ORDER BY employee_id
LIMIT 2000;


-- 10,000 employee deductions
INSERT INTO finance.deductions (
    employee_id,
    component_id,
    amount,
    deduction_date
)
SELECT
    e.employee_id,
    c.component_id,
    ROUND(e.salary / 12 * 0.20, 2),
    DATE '2026-06-30'
FROM hr.employees AS e
CROSS JOIN finance.salary_components AS c
WHERE c.component_name = 'Income Tax';


-- 60,000 payroll records
-- Six synthetic monthly payroll cycles
INSERT INTO finance.payroll (
    employee_id,
    pay_month,
    basic_salary,
    bonus,
    deductions,
    payment_status
)
SELECT
    e.employee_id,
    m.pay_month::DATE,
    ROUND(e.salary / 12, 2),

    COALESCE((
        SELECT SUM(b.bonus_amount)
        FROM finance.bonuses AS b
        WHERE b.employee_id = e.employee_id
          AND b.bonus_date >= m.pay_month
          AND b.bonus_date <
              m.pay_month + INTERVAL '1 month'
    ), 0),

    COALESCE((
        SELECT SUM(d.amount)
        FROM finance.deductions AS d
        WHERE d.employee_id = e.employee_id
          AND d.deduction_date >= m.pay_month
          AND d.deduction_date <
              m.pay_month + INTERVAL '1 month'
    ), 0),

    CASE
        WHEN RANDOM() < 0.95 THEN 'PAID'
        ELSE 'PENDING'
    END

FROM hr.employees AS e

CROSS JOIN generate_series(
    DATE '2026-06-01',
    DATE '2026-11-01',
    INTERVAL '1 month'
) AS m(pay_month);


-- Department budgets
INSERT INTO finance.department_budgets (
    department_id,
    financial_year,
    allocated_budget
)
SELECT
    department_id,
    2026,
    200000000
FROM hr.departments;


-- 5,000 synthetic business expenses
INSERT INTO finance.expenses (
    department_id,
    expense_category,
    amount,
    expense_date,
    description,
    status
)
SELECT
    d.department_id,

    CASE n % 5
        WHEN 0 THEN 'Equipment'
        WHEN 1 THEN 'Software'
        WHEN 2 THEN 'Travel'
        WHEN 3 THEN 'Training'
        ELSE 'Office Supplies'
    END,

    ROUND((100 + RANDOM() * 9900)::NUMERIC, 2),

    DATE '2026-01-01' + (n % 330),

    'Synthetic expense ' || n,

    CASE
        WHEN RANDOM() < 0.85 THEN 'APPROVED'
        ELSE 'PENDING'
    END

FROM generate_series(1, 5000) AS g(n)

JOIN (
    SELECT
        department_id,
        ROW_NUMBER() OVER (
            ORDER BY department_id
        ) AS rn
    FROM hr.departments
) AS d
ON d.rn = (n % 5) + 1;


COMMIT;

ANALYZE finance.payroll;
ANALYZE finance.expenses;
