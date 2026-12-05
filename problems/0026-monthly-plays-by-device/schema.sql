CREATE TABLE plays (
    play_id    bigint PRIMARY KEY,
    viewer_id  int NOT NULL,
    device     text NOT NULL,
    started_at timestamp NOT NULL
);
