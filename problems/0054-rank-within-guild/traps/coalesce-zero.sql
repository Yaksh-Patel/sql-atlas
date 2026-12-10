-- Treats no XP as 0 XP, so a new member ties with members who were tallied on 0 instead of going below them.
SELECT guild_id, player_id, season_xp,
       RANK() OVER (PARTITION BY guild_id ORDER BY COALESCE(season_xp, 0) DESC) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
