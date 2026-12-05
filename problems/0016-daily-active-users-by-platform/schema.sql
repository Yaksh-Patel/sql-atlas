CREATE TABLE events (
    event_id    bigint PRIMARY KEY,
    user_id     int NOT NULL,
    platform    text NOT NULL,
    occurred_at timestamp NOT NULL
);
