-- Treats "consecutive" as "no more than 24 hours since the previous event",
-- instead of consecutive calendar dates.
WITH gaps AS (
    SELECT user_id, event_id, occurred_at,
           occurred_at - LAG(occurred_at) OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS gap
    FROM events
),
numbered AS (
    SELECT user_id, occurred_at,
           SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '1 day' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS streak_no
    FROM gaps
),
streaks AS (
    SELECT user_id, MIN(occurred_at)::date AS streak_start, COUNT(DISTINCT occurred_at::date) AS streak_days
    FROM numbered GROUP BY user_id, streak_no
),
best AS (
    SELECT user_id, streak_start, streak_days,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY streak_days DESC, streak_start) AS pick
    FROM streaks
)
SELECT user_id, streak_start, streak_days FROM best WHERE pick = 1
ORDER BY streak_days DESC, user_id;
