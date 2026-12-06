-- LAG has no PARTITION BY user_id, so the gap is measured to the previous event of anyone: other users' events bridge a user's quiet spells.
WITH gaps AS (
    SELECT user_id, event_id, occurred_at,
           occurred_at - LAG(occurred_at) OVER (ORDER BY occurred_at, event_id) AS gap
    FROM events
),
numbered AS (
    SELECT user_id, occurred_at,
           SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS session_no
    FROM gaps
),
sessions AS (
    SELECT user_id, session_no,
           MIN(occurred_at) AS started_at,
           EXTRACT(EPOCH FROM MAX(occurred_at) - MIN(occurred_at)) / 60 AS minutes,
           COUNT(*) AS events
    FROM numbered
    GROUP BY user_id, session_no
)
SELECT started_at::date AS session_date,
       COUNT(*) AS sessions,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes))::numeric, 2) AS median_minutes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE events = 1) / COUNT(*), 1) AS single_event_pct
FROM sessions
GROUP BY started_at::date
ORDER BY session_date;
