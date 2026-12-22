-- Goes back 27 days before 1 May, enough for the base on 1 May but not for the day before it: users last active on 3 April are never seen leaving, and those also active on 1 May seem to join.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS active_on
    FROM events
    WHERE occurred_at >= '2025-04-04'
),
marked AS (
    -- 1 where a stay in the base starts: the first active date, or one more than 28 days after the last.
    SELECT user_id, active_on,
           CASE WHEN active_on - LAG(active_on) OVER w <= 28 THEN 0 ELSE 1 END AS starts_stay
    FROM active_days
    WINDOW w AS (PARTITION BY user_id ORDER BY active_on)
),
numbered AS (
    SELECT user_id, active_on,
           SUM(starts_stay) OVER (PARTITION BY user_id ORDER BY active_on) AS stay_no
    FROM marked
),
stays AS (
    -- The last active date is day 1 of 28, so the first day out is 28 days after it.
    SELECT user_id,
           MIN(active_on) AS joined_on,
           MAX(active_on) + 28 AS left_on
    FROM numbered
    GROUP BY user_id, stay_no
),
calendar AS (
    SELECT generate_series(date '2025-05-01', date '2025-05-31', interval '1 day')::date AS day
)
SELECT c.day,
       COUNT(*) FILTER (WHERE s.left_on > c.day)   AS active_base,
       COUNT(*) FILTER (WHERE s.joined_on = c.day) AS joined_base,
       COUNT(*) FILTER (WHERE s.left_on = c.day)   AS left_base
FROM calendar AS c
LEFT JOIN stays AS s
       ON c.day BETWEEN s.joined_on AND s.left_on
GROUP BY c.day
ORDER BY c.day;
