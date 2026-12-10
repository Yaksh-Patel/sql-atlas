CREATE TABLE players (
    player_id int PRIMARY KEY,
    handle    text NOT NULL,
    region    text NOT NULL
);

CREATE TABLE season_ratings (
    season_id int NOT NULL,
    player_id int NOT NULL,
    rating    int NOT NULL,
    PRIMARY KEY (season_id, player_id)
);
