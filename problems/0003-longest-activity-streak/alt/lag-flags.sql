-- Flag the start of each streak with LAG, number streaks with a running sum, then DISTINCT ON.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS day FROM events
),
flagged AS (
    SELECT user_id, day,
           CASE WHEN day - LAG(day) OVER (PARTITION BY user_id ORDER BY day) = 1 THEN 0 ELSE 1 END AS starts_streak
    FROM active_days
),
numbered AS (
    SELECT user_id, day,
           SUM(starts_streak) OVER (PARTITION BY user_id ORDER BY day) AS streak_no
    FROM flagged
),
streaks AS (
    SELECT user_id, MIN(day) AS streak_start, COUNT(*) AS streak_days
    FROM numbered
    GROUP BY user_id, streak_no
)
SELECT user_id, streak_start, streak_days
FROM (
    SELECT DISTINCT ON (user_id) user_id, streak_start, streak_days
    FROM streaks
    ORDER BY user_id, streak_days DESC, streak_start
) best
ORDER BY streak_days DESC, user_id;
