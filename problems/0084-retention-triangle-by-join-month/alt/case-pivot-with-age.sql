-- Count months with age() between the two month starts and pivot with COUNT(DISTINCT CASE …); a month is observable when it starts before the first month that the cut-off leaves unfinished, date_trunc('month', cut-off date + 1).
WITH labelled AS (
    SELECT p.player_id,
           date_trunc('month', p.joined_at)::date AS join_month,
           (SELECT EXTRACT(YEAR FROM g) * 12 + EXTRACT(MONTH FROM g)
            FROM age(date_trunc('month', s.started_at), date_trunc('month', p.joined_at)) AS g) AS month_number
    FROM players p
    LEFT JOIN sessions s ON s.player_id = p.player_id
                        AND s.started_at >= p.joined_at
),
open_month AS (
    -- The first month not finished by the cut-off date.
    SELECT date_trunc('month', MAX(started_at)::date + 1) AS first_open FROM sessions
)
SELECT l.join_month,
       COUNT(DISTINCT l.player_id) AS cohort_size,
       CASE WHEN l.join_month < o.first_open
            THEN ROUND(100.0 * COUNT(DISTINCT CASE WHEN l.month_number = 0 THEN l.player_id END)
                       / COUNT(DISTINCT l.player_id), 1) END AS month_0,
       CASE WHEN l.join_month + interval '1 month' < o.first_open
            THEN ROUND(100.0 * COUNT(DISTINCT CASE WHEN l.month_number = 1 THEN l.player_id END)
                       / COUNT(DISTINCT l.player_id), 1) END AS month_1,
       CASE WHEN l.join_month + interval '2 months' < o.first_open
            THEN ROUND(100.0 * COUNT(DISTINCT CASE WHEN l.month_number = 2 THEN l.player_id END)
                       / COUNT(DISTINCT l.player_id), 1) END AS month_2,
       CASE WHEN l.join_month + interval '3 months' < o.first_open
            THEN ROUND(100.0 * COUNT(DISTINCT CASE WHEN l.month_number = 3 THEN l.player_id END)
                       / COUNT(DISTINCT l.player_id), 1) END AS month_3
FROM labelled l
CROSS JOIN open_month o
GROUP BY l.join_month, o.first_open
ORDER BY l.join_month;
