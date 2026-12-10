-- Counts the guildmates ahead of each member with a correlated subquery: anyone with more XP, or, for a member with no XP, anyone who has XP.
SELECT g.guild_id,
       g.player_id,
       g.season_xp,
       1 + (SELECT COUNT(*)
            FROM guild_members o
            WHERE o.guild_id = g.guild_id
              AND (o.season_xp > g.season_xp
                   OR (g.season_xp IS NULL AND o.season_xp IS NOT NULL))) AS guild_position
FROM guild_members g
ORDER BY guild_id, guild_position, player_id;
