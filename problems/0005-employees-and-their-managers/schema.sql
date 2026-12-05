CREATE TABLE employees (
    employee_id int PRIMARY KEY,
    full_name   text NOT NULL,
    manager_id  int,
    job_title   text NOT NULL
);
