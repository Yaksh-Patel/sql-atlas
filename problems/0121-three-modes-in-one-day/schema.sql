CREATE TABLE matches (
    match_id   bigint PRIMARY KEY,
    mode       text NOT NULL,
    started_at timestamp NOT NULL,
    ended_at   timestamp
);

CREATE TABLE match_players (
    match_id  bigint NOT NULL REFERENCES matches (match_id),
    player_id int NOT NULL,
    result    text,
    PRIMARY KEY (match_id, player_id)
);
