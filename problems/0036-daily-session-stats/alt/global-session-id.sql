-- Numbers sessions across all users at once: every user's first event is flagged as a start, so one running SUM gives a session id that is unique on its own.
WITH flagged AS (
    SELECT user_id, event_id, occurred_at,
           CASE WHEN LAG(occurred_at) OVER w IS NULL
                  OR occurred_at - LAG(occurred_at) OVER w > INTERVAL '30 minutes'
                THEN 1 ELSE 0 END AS starts_session
    FROM events
    WINDOW w AS (PARTITION BY user_id ORDER BY occurred_at, event_id)
),
numbered AS (
    SELECT occurred_at,
           SUM(starts_session) OVER (ORDER BY user_id, occurred_at, event_id) AS session_id
    FROM flagged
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
       ROUND(100.0 * SUM(CASE WHEN events = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS single_event_pct
FROM sessions
GROUP BY started_at::date
ORDER BY session_date;
