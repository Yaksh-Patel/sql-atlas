CREATE TABLE referrals (
    referral_id int PRIMARY KEY,
    patient_id  int NOT NULL,
    referred_on date NOT NULL
);

CREATE TABLE appointments (
    appointment_id int PRIMARY KEY,
    patient_id     int NOT NULL,
    referral_id    int,
    visit_type     text NOT NULL,
    status         text NOT NULL,
    scheduled_at   timestamp NOT NULL
);

CREATE INDEX appointments_referral ON appointments (referral_id);
