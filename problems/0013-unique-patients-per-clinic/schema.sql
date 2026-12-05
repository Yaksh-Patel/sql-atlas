CREATE TABLE patients (
    patient_id    int PRIMARY KEY,
    clinic_id     int NOT NULL,
    email         text,
    registered_at timestamp NOT NULL
);
