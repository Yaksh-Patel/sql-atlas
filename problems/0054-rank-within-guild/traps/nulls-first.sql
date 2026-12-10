-- ORDER BY season_xp DESC without NULLS LAST: Postgres sorts NULLs first in a descending sort, so new members take position 1.
SELECT guild_id, player_id, season_xp,
       RANK() OVER (PARTITION BY guild_id ORDER BY season_xp DESC) AS guild_position
FROM guild_members
ORDER BY guild_id, guild_position, player_id;
