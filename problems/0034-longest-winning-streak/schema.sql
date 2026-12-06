CREATE TABLE seasons (
    season_id int PRIMARY KEY,
    starts_at timestamp NOT NULL,
    ends_at   timestamp NOT NULL
);

CREATE TABLE matches (
    match_id   bigint PRIMARY KEY,
    started_at timestamp NOT NULL
);

CREATE TABLE match_players (
    match_id  bigint NOT NULL,
    player_id int NOT NULL,
    result    text NOT NULL,
    PRIMARY KEY (match_id, player_id)
);
