-- Orders the window ascending, so the member with the least XP comes first.
SELECT guild_id, player_id, season_xp,
       RANK() OVER (PARTITION BY guild_id ORDER BY season_xp) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
