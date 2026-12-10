-- ROW_NUMBER gives tied members different positions instead of sharing one.
SELECT guild_id, player_id, season_xp,
       ROW_NUMBER() OVER (PARTITION BY guild_id ORDER BY season_xp DESC NULLS LAST, player_id) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
