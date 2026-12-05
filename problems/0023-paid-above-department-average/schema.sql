CREATE TABLE departments (
    department_id int PRIMARY KEY,
    name          text NOT NULL,
    office        text NOT NULL
);

CREATE TABLE employees (
    employee_id   int PRIMARY KEY,
    full_name     text NOT NULL,
    department_id int REFERENCES departments (department_id),
    salary        numeric(10,2) NOT NULL,
    left_on       date
);
