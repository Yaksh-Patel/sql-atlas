-- Gives each user a single stay from their first event to 28 days after their last, so breaks in the middle disappear.
WITH stays AS (
    SELECT user_id,
           MIN(occurred_at::date) AS joined_on,
           MAX(occurred_at::date) + 28 AS left_on
    FROM events
    GROUP BY user_id
),
calendar AS (
    SELECT generate_series(date '2025-05-01', date '2025-05-31', interval '1 day')::date AS day
)
SELECT c.day,
       COUNT(*) FILTER (WHERE s.left_on > c.day)   AS active_base,
       COUNT(*) FILTER (WHERE s.joined_on = c.day) AS joined_base,
       COUNT(*) FILTER (WHERE s.left_on = c.day)   AS left_base
FROM calendar AS c
LEFT JOIN stays AS s ON c.day BETWEEN s.joined_on AND s.left_on
GROUP BY c.day
ORDER BY c.day;
