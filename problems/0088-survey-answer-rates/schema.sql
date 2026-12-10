CREATE TABLE survey_responses (
    response_id    int PRIMARY KEY,
    customer_id    int NOT NULL,
    survey_version smallint NOT NULL,
    submitted_at   timestamp NOT NULL,
    answers        jsonb NOT NULL
);
