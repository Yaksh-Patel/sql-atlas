-- Keys each session by its start time: a running MAX carries the latest session start forward to every event after it.
WITH marked AS (
    SELECT user_id, event_id, occurred_at,
           CASE WHEN occurred_at - LAG(occurred_at) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id)
                     <= INTERVAL '30 minutes'
                THEN NULL ELSE occurred_at END AS start_mark
    FROM events
),
keyed AS (
    SELECT user_id, occurred_at,
           MAX(start_mark) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS started_at
    FROM marked
),
sessions AS (
    SELECT user_id, started_at,
           EXTRACT(EPOCH FROM MAX(occurred_at) - started_at) / 60 AS minutes,
           COUNT(*) AS events
    FROM keyed
    GROUP BY user_id, started_at
)
SELECT started_at::date AS session_date,
       COUNT(*) AS sessions,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes))::numeric, 2) AS median_minutes,
       ROUND(AVG(CASE WHEN events = 1 THEN 100.0 ELSE 0 END), 1) AS single_event_pct
FROM sessions
GROUP BY started_at::date
ORDER BY session_date;
