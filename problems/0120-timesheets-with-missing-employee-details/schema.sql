CREATE TABLE employees (
    employee_id int PRIMARY KEY,
    full_name   text NOT NULL,
    job_title   text,
    cost_centre text
);

-- Loaded from the time-tracking tool: employee_id is typed by hand and isn't checked against employees.
CREATE TABLE timesheets (
    timesheet_id  int PRIMARY KEY,
    employee_id   int,
    week_starting date NOT NULL,
    hours         numeric(4,1) NOT NULL
);
