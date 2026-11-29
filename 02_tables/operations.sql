
-- Enterprise Workforce & Business Analytics
-- Attendance, Projects and Operations

CREATE SCHEMA IF NOT EXISTS operations;

BEGIN;

-- Table 01: Employee attendance
CREATE TABLE hr.attendance (
    attendance_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    attendance_date DATE NOT NULL,

    check_in TIME,
    check_out TIME,

    status VARCHAR(20) NOT NULL
        CHECK (status IN (
            'PRESENT', 'ABSENT', 'LEAVE', 'REMOTE'
        )),

    hours_worked NUMERIC(5,2)
        GENERATED ALWAYS AS (
            EXTRACT(EPOCH FROM
                (check_out - check_in)
            ) / 3600
        ) STORED,

    UNIQUE (employee_id, attendance_date),

    CHECK (
        (
            status IN ('PRESENT', 'REMOTE')
            AND check_in IS NOT NULL
            AND check_out IS NOT NULL
            AND check_out > check_in
        )
        OR
        (
            status IN ('ABSENT', 'LEAVE')
            AND check_in IS NULL
            AND check_out IS NULL
        )
    )
);


-- Table 02: Leave requests
CREATE TABLE hr.leave_requests (
    leave_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    leave_type VARCHAR(30) NOT NULL
        CHECK (leave_type IN (
            'ANNUAL', 'SICK', 'PERSONAL'
        )),

    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    total_days INTEGER
        GENERATED ALWAYS AS (
            end_date - start_date + 1
        ) STORED,

    status VARCHAR(20) NOT NULL
        DEFAULT 'PENDING'
        CHECK (status IN (
            'PENDING', 'APPROVED', 'REJECTED'
        )),

    reason TEXT,

    CHECK (end_date >= start_date)
);


-- Table 03: Company projects
CREATE TABLE operations.projects (
    project_id INTEGER GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    project_name VARCHAR(200) NOT NULL UNIQUE,

    department_id INTEGER NOT NULL
        REFERENCES hr.departments(department_id),

    manager_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    budget NUMERIC(14,2) NOT NULL
        CHECK (budget > 0),

    status VARCHAR(20) NOT NULL
        CHECK (status IN (
            'PLANNED', 'IN_PROGRESS',
            'COMPLETED', 'CANCELLED'
        )),

    CHECK (end_date >= start_date)
);


-- Table 04: Project team members
CREATE TABLE operations.project_members (
    project_id INTEGER NOT NULL
        REFERENCES operations.projects(project_id),

    employee_id INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    project_role VARCHAR(100) NOT NULL,

    joined_at DATE NOT NULL,

    PRIMARY KEY (project_id, employee_id)
);


-- Table 05: Project tasks
CREATE TABLE operations.tasks (
    task_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    project_id INTEGER NOT NULL,

    assigned_to INTEGER NOT NULL,

    task_title VARCHAR(200) NOT NULL,

    priority VARCHAR(20) NOT NULL
        CHECK (priority IN (
            'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'
        )),

    status VARCHAR(20) NOT NULL
        CHECK (status IN (
            'TODO', 'IN_PROGRESS',
            'REVIEW', 'COMPLETED'
        )),

    created_at DATE NOT NULL,
    due_date DATE NOT NULL,

    estimated_hours NUMERIC(8,2) NOT NULL
        CHECK (estimated_hours > 0),

    actual_hours NUMERIC(8,2) NOT NULL DEFAULT 0
        CHECK (actual_hours >= 0),

    FOREIGN KEY (project_id, assigned_to)
        REFERENCES operations.project_members(
            project_id, employee_id
        ),

    CHECK (due_date >= created_at)
);


-- Table 06: Task activity updates
CREATE TABLE operations.task_updates (
    update_id BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    task_id BIGINT NOT NULL
        REFERENCES operations.tasks(task_id),

    updated_by INTEGER NOT NULL
        REFERENCES hr.employees(employee_id),

    update_message TEXT NOT NULL,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);


-- Performance indexes
CREATE INDEX idx_attendance_date
ON hr.attendance(attendance_date);

CREATE INDEX idx_leave_employee
ON hr.leave_requests(employee_id);

CREATE INDEX idx_projects_department
ON operations.projects(department_id);

CREATE INDEX idx_project_members_employee
ON operations.project_members(employee_id);

CREATE INDEX idx_tasks_project_status
ON operations.tasks(project_id, status);

CREATE INDEX idx_tasks_assigned_to
ON operations.tasks(assigned_to);

CREATE INDEX idx_task_updates_task
ON operations.task_updates(task_id);

COMMIT;
