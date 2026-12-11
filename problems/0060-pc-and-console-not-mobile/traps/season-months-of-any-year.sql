-- Picks the season by month number alone (July to September of any year), so a mobile session from August 2024 rules a player out.
WITH season AS (
    SELECT player_id, platform
    FROM sessions
    WHERE EXTRACT(MONTH FROM started_at) BETWEEN 7 AND 9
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
