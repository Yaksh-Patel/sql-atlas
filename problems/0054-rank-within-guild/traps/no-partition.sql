-- No PARTITION BY: ranks every member against all guilds at once, so positions don't restart per guild.
SELECT guild_id, player_id, season_xp,
       RANK() OVER (ORDER BY season_xp DESC NULLS LAST) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
