-- Measures gaps between timestamps instead of dates: 09:00 to 21:00 twenty-eight days later is more than 28 days of hours, so a user who never left is counted as leaving and joining.
WITH marked AS (
    SELECT user_id, occurred_at,
           CASE WHEN occurred_at - LAG(occurred_at) OVER (PARTITION BY user_id ORDER BY occurred_at)
                     <= interval '28 days' THEN 0 ELSE 1 END AS starts_stay
    FROM events
),
numbered AS (
    SELECT user_id, occurred_at,
           SUM(starts_stay) OVER (PARTITION BY user_id ORDER BY occurred_at) AS stay_no
    FROM marked
),
stays AS (
    SELECT user_id,
           MIN(occurred_at)::date AS joined_on,
           MAX(occurred_at)::date + 28 AS left_on
    FROM numbered
    GROUP BY user_id, stay_no
),
calendar AS (
    SELECT generate_series(date '2025-05-01', date '2025-05-31', interval '1 day')::date AS day
)
SELECT c.day,
       COUNT(DISTINCT s.user_id) FILTER (WHERE s.left_on > c.day) AS active_base,
       COUNT(*) FILTER (WHERE s.joined_on = c.day) AS joined_base,
       COUNT(*) FILTER (WHERE s.left_on = c.day)   AS left_base
FROM calendar AS c
LEFT JOIN stays AS s ON c.day BETWEEN s.joined_on AND s.left_on
GROUP BY c.day
ORDER BY c.day;
