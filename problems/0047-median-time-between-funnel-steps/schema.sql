CREATE TABLE site_events (
    event_id    bigint PRIMARY KEY,
    visitor_id  int NOT NULL,
    event_type  text NOT NULL,
    occurred_at timestamp NOT NULL
);
