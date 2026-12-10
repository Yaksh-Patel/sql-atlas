CREATE TABLE employees (
    employee_id int PRIMARY KEY,
    full_name   text NOT NULL,
    hired_on    date NOT NULL,
    left_on     date
);

CREATE TABLE courses (
    course_code text PRIMARY KEY,
    title       text NOT NULL,
    mandatory   boolean NOT NULL
);

CREATE TABLE training_completions (
    completion_id   int PRIMARY KEY,
    employee_id     int,
    contractor_name text,
    course_code     text NOT NULL,
    completed_on    date NOT NULL,
    CHECK ((employee_id IS NULL) <> (contractor_name IS NULL))
);
