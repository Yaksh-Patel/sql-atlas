-- Uses the day of the year as the counter, which restarts at 1 on 1 January.
WITH active_days AS (SELECT DISTINCT user_id, occurred_at::date AS day FROM events),
islands AS (
    SELECT user_id, day,
           EXTRACT(DOY FROM day)::int - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day) AS anchor
    FROM active_days
),
streaks AS (
    SELECT user_id, MIN(day) AS streak_start, COUNT(*) AS streak_days
    FROM islands GROUP BY user_id, anchor
),
best AS (
    SELECT user_id, streak_start, streak_days,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY streak_days DESC, streak_start) AS pick
    FROM streaks
)
SELECT user_id, streak_start, streak_days FROM best WHERE pick = 1
ORDER BY streak_days DESC, user_id;
