CREATE TABLE employees (
    employee_id int PRIMARY KEY,
    full_name   text NOT NULL,
    manager_id  int REFERENCES employees (employee_id),
    left_on     date
);
