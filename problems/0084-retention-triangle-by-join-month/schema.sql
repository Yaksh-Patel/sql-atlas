CREATE TABLE players (
    player_id int PRIMARY KEY,
    handle    text NOT NULL,
    joined_at timestamp NOT NULL
);

CREATE TABLE sessions (
    session_id bigint PRIMARY KEY,
    player_id  int,
    started_at timestamp NOT NULL,
    ended_at   timestamp NOT NULL
);
