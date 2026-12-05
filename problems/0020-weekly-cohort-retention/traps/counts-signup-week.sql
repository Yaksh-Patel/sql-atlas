-- Counts any activity after signing up until the end of week 1, so a user seen only in their
-- signup week is wrongly retained.
WITH cohorts AS (
    SELECT user_id, signed_up_at, date_trunc('week', signed_up_at)::date AS cohort_week FROM users
),
retained AS (
    SELECT DISTINCT c.user_id
    FROM cohorts c JOIN events e ON e.user_id = c.user_id
    WHERE e.occurred_at > c.signed_up_at
      AND e.occurred_at < c.cohort_week + 14
)
SELECT c.cohort_week, COUNT(*) AS cohort_size, COUNT(r.user_id) AS retained_users,
       ROUND(100.0 * COUNT(r.user_id) / COUNT(*), 1) AS retention_pct
FROM cohorts c LEFT JOIN retained r ON r.user_id = c.user_id
GROUP BY c.cohort_week
ORDER BY c.cohort_week;
