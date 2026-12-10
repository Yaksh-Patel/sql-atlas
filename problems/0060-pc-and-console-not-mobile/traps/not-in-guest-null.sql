-- NOT IN against the mobile list: a guest mobile session puts a NULL in the list, NOT IN is never true, and nobody qualifies.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE started_at >= '2025-07-01' AND started_at < '2025-10-01'
),
both_platforms AS (
    SELECT player_id FROM season WHERE platform = 'pc'
    INTERSECT
    SELECT player_id FROM season WHERE platform = 'console'
)
SELECT p.player_id, p.handle
FROM both_platforms b
JOIN players p ON p.player_id = b.player_id
WHERE b.player_id NOT IN (SELECT player_id FROM season WHERE platform = 'mobile');
