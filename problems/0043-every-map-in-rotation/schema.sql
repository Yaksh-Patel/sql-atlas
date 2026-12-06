CREATE TABLE players (
    player_id int PRIMARY KEY,
    handle    text NOT NULL
);

CREATE TABLE maps (
    map_id      int PRIMARY KEY,
    name        text NOT NULL,
    in_rotation boolean NOT NULL
);

CREATE TABLE matches (
    match_id   bigint PRIMARY KEY,
    map_id     int,
    mode       text NOT NULL,
    started_at timestamp NOT NULL
);

CREATE TABLE match_players (
    match_id  bigint NOT NULL,
    player_id int NOT NULL,
    result    text NOT NULL,
    PRIMARY KEY (match_id, player_id)
);
