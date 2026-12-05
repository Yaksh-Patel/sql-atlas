-- A streak starts on a day with no activity the day before and ends on a day with none the day after.
WITH d AS (SELECT DISTINCT user_id, occurred_at::date AS day FROM events),
starts AS (
    SELECT user_id, day FROM d
    WHERE NOT EXISTS (SELECT 1 FROM d p WHERE p.user_id = d.user_id AND p.day = d.day - 1)
),
ends AS (
    SELECT user_id, day FROM d
    WHERE NOT EXISTS (SELECT 1 FROM d n WHERE n.user_id = d.user_id AND n.day = d.day + 1)
),
streaks AS (
    SELECT s.user_id, s.day AS streak_start,
           (SELECT MIN(e.day) FROM ends e WHERE e.user_id = s.user_id AND e.day >= s.day) - s.day + 1 AS streak_days
    FROM starts s
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY user_id ORDER BY streak_days DESC, streak_start) AS r
    FROM streaks
)
SELECT user_id, streak_start, streak_days FROM ranked WHERE r = 1
ORDER BY streak_days DESC, user_id;
