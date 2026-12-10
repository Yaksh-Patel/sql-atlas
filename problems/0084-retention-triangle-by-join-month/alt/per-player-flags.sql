-- One row per player with a 0/1 flag per month (MAX over their sessions from a LEFT JOIN), then average the flags per cohort; a month index year * 12 + month decides which months the cut-off has finished.
WITH per_player AS (
    SELECT p.player_id,
           date_trunc('month', p.joined_at)::date AS join_month,
           EXTRACT(YEAR FROM p.joined_at) * 12 + EXTRACT(MONTH FROM p.joined_at) AS join_index,
           MAX(CASE WHEN s.month_index = EXTRACT(YEAR FROM p.joined_at) * 12 + EXTRACT(MONTH FROM p.joined_at)     THEN 1 ELSE 0 END) AS m0,
           MAX(CASE WHEN s.month_index = EXTRACT(YEAR FROM p.joined_at) * 12 + EXTRACT(MONTH FROM p.joined_at) + 1 THEN 1 ELSE 0 END) AS m1,
           MAX(CASE WHEN s.month_index = EXTRACT(YEAR FROM p.joined_at) * 12 + EXTRACT(MONTH FROM p.joined_at) + 2 THEN 1 ELSE 0 END) AS m2,
           MAX(CASE WHEN s.month_index = EXTRACT(YEAR FROM p.joined_at) * 12 + EXTRACT(MONTH FROM p.joined_at) + 3 THEN 1 ELSE 0 END) AS m3
    FROM players p
    LEFT JOIN (
        SELECT player_id, started_at,
               EXTRACT(YEAR FROM started_at) * 12 + EXTRACT(MONTH FROM started_at) AS month_index
        FROM sessions
    ) s ON s.player_id = p.player_id AND s.started_at >= p.joined_at
    GROUP BY p.player_id, p.joined_at
),
cut_off AS (
    -- The month that the day after the cut-off falls in is the first one not finished.
    SELECT EXTRACT(YEAR FROM MAX(started_at)::date + 1) * 12
         + EXTRACT(MONTH FROM MAX(started_at)::date + 1) AS open_index
    FROM sessions
)
SELECT pp.join_month,
       COUNT(*) AS cohort_size,
       CASE WHEN MAX(pp.join_index) + 0 < o.open_index THEN ROUND(100 * AVG(pp.m0), 1) END AS month_0,
       CASE WHEN MAX(pp.join_index) + 1 < o.open_index THEN ROUND(100 * AVG(pp.m1), 1) END AS month_1,
       CASE WHEN MAX(pp.join_index) + 2 < o.open_index THEN ROUND(100 * AVG(pp.m2), 1) END AS month_2,
       CASE WHEN MAX(pp.join_index) + 3 < o.open_index THEN ROUND(100 * AVG(pp.m3), 1) END AS month_3
FROM per_player pp
CROSS JOIN cut_off o
GROUP BY pp.join_month, o.open_index
ORDER BY pp.join_month;
