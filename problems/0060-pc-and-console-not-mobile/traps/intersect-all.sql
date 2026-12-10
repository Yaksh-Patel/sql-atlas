-- INTERSECT ALL and EXCEPT ALL keep duplicates: a player with several PC and several console sessions is listed several times.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE started_at >= '2025-07-01' AND started_at < '2025-10-01'
),
invited AS (
    (SELECT player_id FROM season WHERE platform = 'pc'
     INTERSECT ALL
     SELECT player_id FROM season WHERE platform = 'console')
    EXCEPT ALL
    SELECT player_id FROM season WHERE platform = 'mobile'
)
SELECT p.player_id, p.handle
FROM invited i
JOIN players p ON p.player_id = i.player_id;
