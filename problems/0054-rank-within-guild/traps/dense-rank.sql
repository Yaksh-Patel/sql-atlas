-- DENSE_RANK shares positions but doesn't skip after a tie: 1, 2, 2, 3 instead of 1, 2, 2, 4.
SELECT guild_id, player_id, season_xp,
       DENSE_RANK() OVER (PARTITION BY guild_id ORDER BY season_xp DESC NULLS LAST) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
