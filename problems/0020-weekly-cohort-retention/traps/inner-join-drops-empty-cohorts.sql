-- Joins cohort sizes to retained counts with an inner join, so a cohort with nobody retained
-- has no retained row and disappears.
WITH cohorts AS (
    SELECT user_id, date_trunc('week', signed_up_at)::date AS cohort_week FROM users
),
sizes AS (
    SELECT cohort_week, COUNT(*) AS cohort_size FROM cohorts GROUP BY cohort_week
),
kept AS (
    SELECT c.cohort_week, COUNT(DISTINCT c.user_id) AS retained_users
    FROM cohorts c JOIN events e ON e.user_id = c.user_id
    WHERE e.occurred_at >= c.cohort_week + 7 AND e.occurred_at < c.cohort_week + 14
    GROUP BY c.cohort_week
)
SELECT s.cohort_week, s.cohort_size, k.retained_users,
       ROUND(100.0 * k.retained_users / s.cohort_size, 1) AS retention_pct
FROM sizes s JOIN kept k ON k.cohort_week = s.cohort_week
ORDER BY s.cohort_week;
