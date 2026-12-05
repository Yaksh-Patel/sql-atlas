-- Breaks a tie between equally long streaks by the latest one instead of the earliest.
WITH active_days AS (SELECT DISTINCT user_id, occurred_at::date AS day FROM events),
islands AS (
    SELECT user_id, day, day - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day))::int AS anchor
    FROM active_days
),
streaks AS (
    SELECT user_id, MIN(day) AS streak_start, COUNT(*) AS streak_days
    FROM islands GROUP BY user_id, anchor
),
best AS (
    SELECT user_id, streak_start, streak_days,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY streak_days DESC, streak_start DESC) AS pick
    FROM streaks
)
SELECT user_id, streak_start, streak_days FROM best WHERE pick = 1
ORDER BY streak_days DESC, user_id;
