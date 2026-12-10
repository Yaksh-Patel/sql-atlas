CREATE TABLE clinics (
    clinic_id int PRIMARY KEY,
    name      text NOT NULL,
    city      text NOT NULL
);

CREATE TABLE visit_types (
    visit_type text PRIMARY KEY,
    label      text NOT NULL,
    is_active  boolean NOT NULL
);

CREATE TABLE appointments (
    appointment_id int PRIMARY KEY,
    patient_id     int NOT NULL,
    clinic_id      int NOT NULL REFERENCES clinics (clinic_id),
    visit_type     text NOT NULL REFERENCES visit_types (visit_type),
    status         text NOT NULL,
    scheduled_at   timestamp NOT NULL
);
