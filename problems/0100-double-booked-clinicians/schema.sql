CREATE TABLE appointments (
    appointment_id int PRIMARY KEY,
    patient_id     int NOT NULL,
    provider_id    int NOT NULL,
    status         text NOT NULL,
    scheduled_at   timestamp NOT NULL,
    duration_min   int NOT NULL
);
