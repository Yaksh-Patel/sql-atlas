CREATE TABLE guild_members (
    player_id  int PRIMARY KEY,
    guild_id   int NOT NULL,
    season_xp  int,
    joined_at  timestamp NOT NULL
);
