-- Put the week-1 condition in the LEFT JOIN's ON clause and count distinct matched users.
WITH cohorts AS (
    SELECT user_id, date_trunc('week', signed_up_at) AS cohort_start
    FROM users
)
SELECT c.cohort_start::date AS cohort_week,
       COUNT(DISTINCT c.user_id) AS cohort_size,
       COUNT(DISTINCT e.user_id) AS retained_users,
       ROUND(100.0 * COUNT(DISTINCT e.user_id) / COUNT(DISTINCT c.user_id), 1) AS retention_pct
FROM cohorts c
LEFT JOIN events e
       ON e.user_id = c.user_id
      AND e.occurred_at >= c.cohort_start + interval '7 days'
      AND e.occurred_at <  c.cohort_start + interval '14 days'
GROUP BY c.cohort_start
ORDER BY cohort_week;
