-- UNION instead of INTERSECT: keeps players who played on PC or on console, not both.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE started_at >= '2025-07-01' AND started_at < '2025-10-01'
),
invited AS (
    (SELECT player_id FROM season WHERE platform = 'pc'
     UNION
     SELECT player_id FROM season WHERE platform = 'console')
    EXCEPT
    SELECT player_id FROM season WHERE platform = 'mobile'
)
SELECT p.player_id, p.handle
FROM invited i
JOIN players p ON p.player_id = i.player_id;
