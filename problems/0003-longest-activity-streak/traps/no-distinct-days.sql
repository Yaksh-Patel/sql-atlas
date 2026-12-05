-- Numbers events instead of active dates, so several events on one day split the streak.
WITH islands AS (
    SELECT user_id, occurred_at::date AS day,
           occurred_at::date - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY occurred_at, event_id))::int AS anchor
    FROM events
),
streaks AS (
    SELECT user_id, MIN(day) AS streak_start, COUNT(DISTINCT day) AS streak_days
    FROM islands GROUP BY user_id, anchor
),
best AS (
    SELECT user_id, streak_start, streak_days,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY streak_days DESC, streak_start) AS pick
    FROM streaks
)
SELECT user_id, streak_start, streak_days FROM best WHERE pick = 1
ORDER BY streak_days DESC, user_id;
