-- LAG over only the months that have uses, with a default of 0 for the first one, and a check that all five months February to June are there (any gap from February on means a month of 0, which can't be growth).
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
           LAG(users, 1, 0::bigint) OVER (PARTITION BY feature ORDER BY month) AS prev_users
    FROM monthly
)
SELECT feature,
       MAX(users) FILTER (WHERE month = DATE '2025-06-01') AS june_users
FROM compared
GROUP BY feature
HAVING COUNT(*) FILTER (WHERE month >= DATE '2025-02-01') = 5
   AND bool_and(users > prev_users)
ORDER BY june_users DESC, feature;
