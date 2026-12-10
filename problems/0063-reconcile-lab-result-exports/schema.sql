CREATE TABLE lab_export (
    line_no    int PRIMARY KEY,
    patient_id int NOT NULL,
    test_code  text NOT NULL,
    taken_on   date NOT NULL,
    value      numeric,
    unit       text
);

CREATE TABLE record_export (
    line_no    int PRIMARY KEY,
    patient_id int NOT NULL,
    test_code  text NOT NULL,
    taken_on   date NOT NULL,
    value      numeric,
    unit       text
);
