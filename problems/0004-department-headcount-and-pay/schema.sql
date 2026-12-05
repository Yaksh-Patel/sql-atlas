CREATE TABLE employees (
    employee_id   int PRIMARY KEY,
    full_name     text NOT NULL,
    department_id int,
    salary        numeric(10,2) NOT NULL,
    hired_on      date NOT NULL,
    left_on       date
);
