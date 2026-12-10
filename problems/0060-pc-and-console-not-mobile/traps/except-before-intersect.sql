-- pc EXCEPT mobile INTERSECT console without brackets: INTERSECT binds first, so this is pc EXCEPT (mobile ∩ console) and keeps PC-only players.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE started_at >= '2025-07-01' AND started_at < '2025-10-01'
),
invited AS (
    SELECT player_id FROM season WHERE platform = 'pc'
    EXCEPT
    SELECT player_id FROM season WHERE platform = 'mobile'
    INTERSECT
    SELECT player_id FROM season WHERE platform = 'console'
)
SELECT p.player_id, p.handle
FROM invited i
JOIN players p ON p.player_id = i.player_id;
