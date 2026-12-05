CREATE TABLE users (
    user_id      int PRIMARY KEY,
    signed_up_at timestamp NOT NULL
);

CREATE TABLE events (
    event_id    bigint PRIMARY KEY,
    user_id     int NOT NULL REFERENCES users (user_id),
    event_type  text NOT NULL,
    occurred_at timestamp NOT NULL
);
