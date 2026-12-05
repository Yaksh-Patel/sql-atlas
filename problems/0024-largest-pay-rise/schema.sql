CREATE TABLE salary_history (
    record_id    int PRIMARY KEY,
    employee_id  int NOT NULL,
    effective_on date NOT NULL,
    salary       int NOT NULL,
    UNIQUE (employee_id, effective_on)
);
