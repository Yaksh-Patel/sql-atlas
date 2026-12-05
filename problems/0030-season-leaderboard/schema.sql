CREATE TABLE scores (
    attempt_id  bigint PRIMARY KEY,
    player_id   int NOT NULL,
    season_id   int NOT NULL,
    points      int NOT NULL,
    finished_at timestamp NOT NULL
);
