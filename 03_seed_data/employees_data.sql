
-- Generate 10,000 synthetic employee records

INSERT INTO hr.employees (
    first_name,
    last_name,
    email,
    job_title,
    salary,
    hire_date,
    department_id,
    is_active
)
SELECT
    'Employee_' || n,
    'Demo_' || n,
    'employee' || n || '@example.com',

    CASE (n % 5)
        WHEN 0 THEN 'Junior Analyst'
        WHEN 1 THEN 'Software Engineer'
        WHEN 2 THEN 'Senior Engineer'
        WHEN 3 THEN 'Manager'
        ELSE 'Data Analyst'
    END,

    ROUND((30000 + RANDOM() * 90000)::NUMERIC, 2),

    DATE '2018-01-01' + FLOOR(RANDOM() * 3000)::INTEGER,

    (n % 5) + 1,

    RANDOM() < 0.95

FROM generate_series(1, 10000) AS g(n);

