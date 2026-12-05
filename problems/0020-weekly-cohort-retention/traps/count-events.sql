-- Counts week-1 events instead of distinct users, so a user with several events counts several times.
WITH cohorts AS (
    SELECT user_id, date_trunc('week', signed_up_at)::date AS cohort_week FROM users
)
SELECT c.cohort_week,
       COUNT(DISTINCT c.user_id) AS cohort_size,
       COUNT(e.event_id) AS retained_users,
       ROUND(100.0 * COUNT(e.event_id) / COUNT(DISTINCT c.user_id), 1) AS retention_pct
FROM cohorts c
LEFT JOIN events e
       ON e.user_id = c.user_id
      AND e.occurred_at >= c.cohort_week + 7
      AND e.occurred_at <  c.cohort_week + 14
GROUP BY c.cohort_week
ORDER BY c.cohort_week;
