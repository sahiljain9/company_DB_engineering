
-- Financial Analytics Queries


-- Query 01: Monthly payroll expenditure
SELECT
    pay_month,
    COUNT(*) AS payroll_records,
    SUM(gross_salary) AS gross_payroll,
    SUM(net_salary) AS net_payroll
FROM finance.payroll
GROUP BY pay_month
ORDER BY pay_month;


-- Query 02: Department payroll expenditure
SELECT
    d.department_name,
    SUM(p.net_salary) AS total_payroll
FROM finance.payroll AS p
JOIN hr.employees AS e
    ON p.employee_id = e.employee_id
JOIN hr.departments AS d
    ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY total_payroll DESC;


-- Query 03: Payment status
SELECT
    payment_status,
    COUNT(*) AS total_records,
    SUM(net_salary) AS total_amount
FROM finance.payroll
GROUP BY payment_status;


-- Query 04: Highest paid employees
SELECT
    e.first_name,
    e.last_name,
    SUM(p.net_salary) AS total_net_salary
FROM finance.payroll AS p
JOIN hr.employees AS e
    ON p.employee_id = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY total_net_salary DESC
LIMIT 10;


-- Query 05: Total bonus expenditure
SELECT
    COUNT(*) AS bonus_records,
    SUM(bonus_amount) AS total_bonuses,
    ROUND(AVG(bonus_amount), 2) AS average_bonus
FROM finance.bonuses;


-- Query 06: Expenses by category
SELECT
    expense_category,
    COUNT(*) AS expense_count,
    SUM(amount) AS total_expenses
FROM finance.expenses
WHERE status = 'APPROVED'
GROUP BY expense_category
ORDER BY total_expenses DESC;


-- Query 07: Pending payments
SELECT
    pay_month,
    COUNT(*) AS pending_payments,
    SUM(net_salary) AS pending_amount
FROM finance.payroll
WHERE payment_status = 'PENDING'
GROUP BY pay_month
ORDER BY pay_month;


-- Query 08: Department budget utilization
WITH payroll_cost AS (
    SELECT
        e.department_id,
        EXTRACT(YEAR FROM p.pay_month)::INTEGER AS yr,
        SUM(p.gross_salary) AS total_payroll
    FROM finance.payroll AS p
    JOIN hr.employees AS e
        ON p.employee_id = e.employee_id
    GROUP BY e.department_id, yr
),
expense_cost AS (
    SELECT
        department_id,
        EXTRACT(YEAR FROM expense_date)::INTEGER AS yr,
        SUM(amount) AS total_expenses
    FROM finance.expenses
    WHERE status = 'APPROVED'
    GROUP BY department_id, yr
)
SELECT
    d.department_name,
    b.financial_year,
    b.allocated_budget,

    COALESCE(p.total_payroll, 0)
        + COALESCE(x.total_expenses, 0)
        AS utilized_budget,

    b.allocated_budget
        - COALESCE(p.total_payroll, 0)
        - COALESCE(x.total_expenses, 0)
        AS remaining_budget,

    ROUND(
        (
            COALESCE(p.total_payroll, 0)
            + COALESCE(x.total_expenses, 0)
        ) / b.allocated_budget * 100,
        2
    ) AS utilization_percentage

FROM finance.department_budgets AS b
JOIN hr.departments AS d
    ON b.department_id = d.department_id
LEFT JOIN payroll_cost AS p
    ON b.department_id = p.department_id
    AND b.financial_year = p.yr
LEFT JOIN expense_cost AS x
    ON b.department_id = x.department_id
    AND b.financial_year = x.yr;


-- Query 09: Monthly payroll trend
WITH monthly AS (
    SELECT
        pay_month,
        SUM(net_salary) AS total_payroll
    FROM finance.payroll
    GROUP BY pay_month
)
SELECT
    pay_month,
    total_payroll,
    LAG(total_payroll) OVER (
        ORDER BY pay_month
    ) AS previous_month,
    total_payroll - LAG(total_payroll) OVER (
        ORDER BY pay_month
    ) AS monthly_change
FROM monthly;


-- Query 10: Company financial summary
SELECT
    (SELECT SUM(gross_salary)
     FROM finance.payroll) AS gross_payroll,

    (SELECT SUM(net_salary)
     FROM finance.payroll) AS net_payroll,

    (SELECT SUM(deductions)
     FROM finance.payroll) AS total_deductions,

    (SELECT SUM(amount)
     FROM finance.expenses
     WHERE status = 'APPROVED') AS approved_expenses,

    (SELECT SUM(allocated_budget)
     FROM finance.department_budgets) AS total_budget;
