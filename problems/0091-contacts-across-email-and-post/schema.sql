CREATE TABLE customer_emails (
    email_id    bigint PRIMARY KEY,
    customer_id int NOT NULL,
    sent_at     timestamp NOT NULL,
    template    text NOT NULL,
    bounced     boolean NOT NULL
);

CREATE TABLE letters (
    letter_id    bigint PRIMARY KEY,
    recipient_id int NOT NULL,
    posted_on    date NOT NULL,
    letter_type  text NOT NULL
);
