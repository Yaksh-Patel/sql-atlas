-- Computes one share per cohort and month from the activity rows, then pivots with MAX(CASE …), so a month that is observable but had nobody active has no row and comes out NULL instead of 0.0.
WITH cohorts AS (
    SELECT player_id, joined_at, date_trunc('month', joined_at)::date AS join_month
    FROM players
),
sizes AS (
    SELECT join_month, COUNT(*) AS cohort_size FROM cohorts GROUP BY join_month
),
activity AS (
    SELECT DISTINCT c.player_id, c.join_month,
           (EXTRACT(YEAR FROM s.started_at) * 12 + EXTRACT(MONTH FROM s.started_at))
         - (EXTRACT(YEAR FROM c.join_month) * 12 + EXTRACT(MONTH FROM c.join_month)) AS month_number
    FROM cohorts c
    JOIN sessions s ON s.player_id = c.player_id AND s.started_at >= c.joined_at
),
cut_off AS (SELECT MAX(started_at)::date AS last_day FROM sessions),
shares AS (
    SELECT a.join_month, a.month_number,
           ROUND(100.0 * COUNT(*) / MAX(z.cohort_size), 1) AS pct
    FROM activity a
    JOIN sizes z ON z.join_month = a.join_month
    CROSS JOIN cut_off o
    WHERE a.join_month + (a.month_number + 1) * interval '1 month' <= o.last_day + 1
    GROUP BY a.join_month, a.month_number
)
SELECT z.join_month, z.cohort_size,
       MAX(CASE WHEN sh.month_number = 0 THEN sh.pct END) AS month_0,
       MAX(CASE WHEN sh.month_number = 1 THEN sh.pct END) AS month_1,
       MAX(CASE WHEN sh.month_number = 2 THEN sh.pct END) AS month_2,
       MAX(CASE WHEN sh.month_number = 3 THEN sh.pct END) AS month_3
FROM sizes z
LEFT JOIN shares sh ON sh.join_month = z.join_month
GROUP BY z.join_month, z.cohort_size
ORDER BY z.join_month;
