CREATE TABLE phone_verifications (
    verification_id bigint PRIMARY KEY,
    user_id         int NOT NULL,
    phone_number    text,
    verified_at     timestamp NOT NULL
);
