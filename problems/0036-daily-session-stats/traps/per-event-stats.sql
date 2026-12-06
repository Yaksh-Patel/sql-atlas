-- Tags each event with its session's length but takes the median and the share over event rows, so sessions with more events weigh more.
WITH gaps AS (
    SELECT user_id, event_id, occurred_at,
           occurred_at - LAG(occurred_at) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS gap
    FROM events
),
numbered AS (
    SELECT user_id, occurred_at,
           SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS session_no
    FROM gaps
),
tagged AS (
    SELECT user_id, session_no,
           MIN(occurred_at) OVER s AS started_at,
           EXTRACT(EPOCH FROM MAX(occurred_at) OVER s - MIN(occurred_at) OVER s) / 60 AS minutes,
           COUNT(*) OVER s AS events
    FROM numbered
    WINDOW s AS (PARTITION BY user_id, session_no)
)
SELECT started_at::date AS session_date,
       COUNT(DISTINCT (user_id, session_no)) AS sessions,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes))::numeric, 2) AS median_minutes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE events = 1) / COUNT(*), 1) AS single_event_pct
FROM tagged
GROUP BY started_at::date
ORDER BY session_date;
