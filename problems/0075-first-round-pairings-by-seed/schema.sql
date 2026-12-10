CREATE TABLE tournament_entries (
    tournament_id int NOT NULL,
    player_id     int NOT NULL,
    seed          int NOT NULL,
    withdrawn_at  timestamp,
    PRIMARY KEY (tournament_id, player_id),
    UNIQUE (tournament_id, seed)
);
