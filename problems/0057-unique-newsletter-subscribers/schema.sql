CREATE TABLE newsletter_signups (
    signup_id    int PRIMARY KEY,
    email        text,
    source       text NOT NULL,
    signed_up_at timestamp NOT NULL
);
