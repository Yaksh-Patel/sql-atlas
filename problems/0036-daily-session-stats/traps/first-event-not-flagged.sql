-- Builds one global session id with a running SUM but doesn't flag each user's first event (its LAG is NULL), so a user's first session is glued onto the previous user's last one.
WITH gaps AS (
    SELECT user_id, event_id, occurred_at,
           occurred_at - LAG(occurred_at) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS gap
    FROM events
),
numbered AS (
    SELECT occurred_at,
           SUM(CASE WHEN gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END)
               OVER (ORDER BY user_id, occurred_at, event_id) AS session_id
    FROM gaps
),
sessions AS (
    SELECT session_id,
           MIN(occurred_at) AS started_at,
           EXTRACT(EPOCH FROM MAX(occurred_at) - MIN(occurred_at)) / 60 AS minutes,
           COUNT(*) AS events
    FROM numbered
    GROUP BY session_id
)
SELECT started_at::date AS session_date,
       COUNT(*) AS sessions,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes))::numeric, 2) AS median_minutes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE events = 1) / COUNT(*), 1) AS single_event_pct
FROM sessions
GROUP BY started_at::date
ORDER BY session_date;
