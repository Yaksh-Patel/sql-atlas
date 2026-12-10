CREATE TABLE applicants (
    applicant_id  int PRIMARY KEY,
    full_name     text NOT NULL,
    email         text,
    phone         text,
    cv_url        text,
    portfolio_url text,
    created_at    timestamp NOT NULL
);
