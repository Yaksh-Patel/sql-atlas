CREATE TABLE titles (
    title_id int PRIMARY KEY,
    name     text NOT NULL,
    genre    text NOT NULL
);

CREATE TABLE plays (
    play_id         bigint PRIMARY KEY,
    viewer_id       int NOT NULL,
    title_id        int NOT NULL REFERENCES titles (title_id),
    started_at      timestamp NOT NULL,
    seconds_watched int
);
