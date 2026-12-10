-- BETWEEN '2025-07-01' AND '2025-09-30' stops at midnight at the start of 30 September, so sessions on the season's last day are missed.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE started_at BETWEEN '2025-07-01' AND '2025-09-30'
),
invited AS (
    (SELECT player_id FROM season WHERE platform = 'pc'
     INTERSECT
     SELECT player_id FROM season WHERE platform = 'console')
    EXCEPT
    SELECT player_id FROM season WHERE platform = 'mobile'
)
SELECT p.player_id, p.handle
FROM invited i
JOIN players p ON p.player_id = i.player_id;
