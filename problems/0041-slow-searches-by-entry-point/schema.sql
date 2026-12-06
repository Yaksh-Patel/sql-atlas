CREATE TABLE events (
    event_id    bigint PRIMARY KEY,
    user_id     int NOT NULL,
    event_type  text NOT NULL,
    platform    text NOT NULL,
    occurred_at timestamp NOT NULL,
    properties  jsonb NOT NULL
);
