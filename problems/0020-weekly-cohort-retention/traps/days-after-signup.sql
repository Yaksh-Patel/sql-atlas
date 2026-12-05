-- Measures week 1 as days 7 to 13 after each user's own signup time, not the calendar week after
-- the cohort week, so late-week signups are judged on the wrong days.
WITH cohorts AS (
    SELECT user_id, signed_up_at, date_trunc('week', signed_up_at)::date AS cohort_week FROM users
),
retained AS (
    SELECT DISTINCT c.user_id
    FROM cohorts c JOIN events e ON e.user_id = c.user_id
    WHERE e.occurred_at >= c.signed_up_at + interval '7 days'
      AND e.occurred_at <  c.signed_up_at + interval '14 days'
)
SELECT c.cohort_week, COUNT(*) AS cohort_size, COUNT(r.user_id) AS retained_users,
       ROUND(100.0 * COUNT(r.user_id) / COUNT(*), 1) AS retention_pct
FROM cohorts c LEFT JOIN retained r ON r.user_id = c.user_id
GROUP BY c.cohort_week
ORDER BY c.cohort_week;
