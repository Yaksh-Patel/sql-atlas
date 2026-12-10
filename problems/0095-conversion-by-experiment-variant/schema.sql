CREATE TABLE experiment_exposures (
    exposure_id bigint PRIMARY KEY,
    user_id     int NOT NULL,
    experiment  text NOT NULL,
    variant     text NOT NULL,
    exposed_at  timestamp NOT NULL
);

CREATE TABLE events (
    event_id    bigint PRIMARY KEY,
    user_id     int NOT NULL,
    event_type  text NOT NULL,
    occurred_at timestamp NOT NULL
);

CREATE INDEX events_user_id ON events (user_id);
