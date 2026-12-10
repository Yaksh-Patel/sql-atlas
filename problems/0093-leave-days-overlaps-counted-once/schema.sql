CREATE TABLE absences (
    absence_id  int PRIMARY KEY,
    employee_id int NOT NULL,
    kind        text NOT NULL,
    starts_on   date NOT NULL,
    ends_on     date NOT NULL,
    CHECK (ends_on >= starts_on)
);
