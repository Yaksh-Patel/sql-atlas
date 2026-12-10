-- Calls a month observable only when the next month has begun by the latest session's timestamp (month end <= MAX(started_at)), so the cut-off day itself is not taken as complete and a month that ends on the cut-off date shows NULL.
WITH cohorts AS (
    SELECT player_id, joined_at, date_trunc('month', joined_at)::date AS join_month
    FROM players
),
activity AS (
    SELECT DISTINCT c.player_id,
           (EXTRACT(YEAR FROM s.started_at) * 12 + EXTRACT(MONTH FROM s.started_at))
         - (EXTRACT(YEAR FROM c.join_month) * 12 + EXTRACT(MONTH FROM c.join_month)) AS month_number
    FROM cohorts c
    JOIN sessions s ON s.player_id = c.player_id
                   AND s.started_at >= c.joined_at
),
grid AS (
    SELECT c.join_month,
           COUNT(DISTINCT c.player_id)                                 AS cohort_size,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 0) AS active_0,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 1) AS active_1,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 2) AS active_2,
           COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 3) AS active_3
    FROM cohorts c
    LEFT JOIN activity a ON a.player_id = c.player_id
    GROUP BY c.join_month
),
cut_off AS (
    SELECT MAX(started_at) AS last_seen FROM sessions
)
SELECT g.join_month,
       g.cohort_size,
       CASE WHEN g.join_month + interval '1 month'  <= o.last_seen
            THEN ROUND(100.0 * g.active_0 / g.cohort_size, 1) END AS month_0,
       CASE WHEN g.join_month + interval '2 months' <= o.last_seen
            THEN ROUND(100.0 * g.active_1 / g.cohort_size, 1) END AS month_1,
       CASE WHEN g.join_month + interval '3 months' <= o.last_seen
            THEN ROUND(100.0 * g.active_2 / g.cohort_size, 1) END AS month_2,
       CASE WHEN g.join_month + interval '4 months' <= o.last_seen
            THEN ROUND(100.0 * g.active_3 / g.cohort_size, 1) END AS month_3
FROM grid g
CROSS JOIN cut_off o
ORDER BY g.join_month;
