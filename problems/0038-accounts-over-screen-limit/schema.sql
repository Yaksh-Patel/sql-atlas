CREATE TABLE plans (
    plan         text PRIMARY KEY,
    screen_limit int NOT NULL
);

CREATE TABLE viewers (
    viewer_id int PRIMARY KEY,
    plan      text NOT NULL REFERENCES plans (plan)
);

CREATE TABLE plays (
    play_id         bigint PRIMARY KEY,
    viewer_id       int NOT NULL REFERENCES viewers (viewer_id),
    device          text NOT NULL,
    started_at      timestamp NOT NULL,
    seconds_watched int
);
