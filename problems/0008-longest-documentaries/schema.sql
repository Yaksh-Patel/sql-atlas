CREATE TABLE titles (
    title_id        int PRIMARY KEY,
    name            text NOT NULL,
    genre           text NOT NULL,
    release_year    int NOT NULL,
    runtime_minutes int
);
