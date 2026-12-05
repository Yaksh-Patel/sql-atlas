-- Flag each user with EXISTS on the week of their activity, then average the flags per cohort.
WITH flagged AS (
    SELECT date_trunc('week', u.signed_up_at)::date AS cohort_week,
           EXISTS (SELECT 1 FROM events e
                   WHERE e.user_id = u.user_id
                     AND date_trunc('week', e.occurred_at) = date_trunc('week', u.signed_up_at) + interval '7 days'
                  ) AS retained
    FROM users u
)
SELECT cohort_week,
       COUNT(*) AS cohort_size,
       COUNT(*) FILTER (WHERE retained) AS retained_users,
       ROUND(AVG(CASE WHEN retained THEN 100.0 ELSE 0 END), 1) AS retention_pct
FROM flagged
GROUP BY cohort_week
ORDER BY cohort_week;
