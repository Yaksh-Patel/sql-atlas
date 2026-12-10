CREATE TABLE wards (
    ward_id int PRIMARY KEY,
    name    text NOT NULL
);

CREATE TABLE stays (
    stay_id       int PRIMARY KEY,
    patient_id    int NOT NULL,
    ward_id       int NOT NULL REFERENCES wards (ward_id),
    admitted_at   timestamp NOT NULL,
    discharged_at timestamp,
    CHECK (discharged_at > admitted_at)
);

CREATE TABLE report_period (
    first_day date NOT NULL,
    last_day  date NOT NULL,
    CHECK (first_day <= last_day)
);
