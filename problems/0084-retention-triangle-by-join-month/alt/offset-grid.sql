-- Build every cohort crossed with months 0 to 3 (generate_series), left-join the players active in each calendar month so empty cells count 0, compute the long rows, then pivot them with MAX(…) FILTER.
WITH cohorts AS (
    SELECT player_id, joined_at, date_trunc('month', joined_at)::date AS join_month
    FROM players
),
sizes AS (
    SELECT join_month, COUNT(*) AS cohort_size FROM cohorts GROUP BY join_month
),
cells AS (
    SELECT z.join_month, z.cohort_size, k AS month_number,
           (z.join_month + k * interval '1 month')::date AS cell_start
    FROM sizes z
    CROSS JOIN generate_series(0, 3) AS k
),
active AS (
    SELECT DISTINCT c.join_month, c.player_id,
           date_trunc('month', s.started_at)::date AS played_month
    FROM cohorts c
    JOIN sessions s ON s.player_id = c.player_id AND s.started_at >= c.joined_at
),
cut_off AS (
    SELECT MAX(started_at)::date AS last_day FROM sessions
),
long_form AS (
    SELECT x.join_month, x.cohort_size, x.month_number,
           CASE WHEN (x.cell_start + interval '1 month')::date - 1 <= o.last_day
                THEN ROUND(100.0 * COUNT(a.player_id) / x.cohort_size, 1) END AS pct
    FROM cells x
    CROSS JOIN cut_off o
    LEFT JOIN active a ON a.join_month = x.join_month AND a.played_month = x.cell_start
    GROUP BY x.join_month, x.cohort_size, x.month_number, x.cell_start, o.last_day
)
SELECT join_month, cohort_size,
       MAX(pct) FILTER (WHERE month_number = 0) AS month_0,
       MAX(pct) FILTER (WHERE month_number = 1) AS month_1,
       MAX(pct) FILTER (WHERE month_number = 2) AS month_2,
       MAX(pct) FILTER (WHERE month_number = 3) AS month_3
FROM long_form
GROUP BY join_month, cohort_size
ORDER BY join_month;
