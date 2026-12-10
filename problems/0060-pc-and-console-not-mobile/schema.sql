CREATE TABLE players (
    player_id int PRIMARY KEY,
    handle    text NOT NULL
);

CREATE TABLE sessions (
    session_id bigint PRIMARY KEY,
    player_id  int,
    platform   text NOT NULL,
    started_at timestamp NOT NULL,
    ended_at   timestamp NOT NULL
);
