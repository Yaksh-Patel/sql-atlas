-- LAG over only the months that have uses: an empty month has no row, so it is skipped and the months either side of it are compared directly.
WITH monthly AS (
    SELECT feature,
           date_trunc('month', used_at)::date AS month,
           COUNT(DISTINCT user_id) AS users
    FROM feature_uses
    WHERE used_at >= DATE '2025-01-01'
      AND used_at <  DATE '2025-07-01'
    GROUP BY feature, date_trunc('month', used_at)
),
compared AS (
    SELECT feature, month, users,
           LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users
    FROM monthly
)
SELECT feature,
       MAX(users) FILTER (WHERE month = DATE '2025-06-01') AS june_users
FROM compared
GROUP BY feature
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
ORDER BY june_users DESC, feature;
