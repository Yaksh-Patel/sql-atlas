-- COALESCEs January's missing previous month to 0 and compares it too, so a feature with nobody in January fails (0 is not greater than 0) even if it grew every month after.
WITH monthly AS (
    SELECT feature,
           date_trunc('month', used_at)::date AS month,
           COUNT(DISTINCT user_id) AS users
    FROM feature_uses
    WHERE used_at >= DATE '2025-01-01'
      AND used_at <  DATE '2025-07-01'
    GROUP BY feature, date_trunc('month', used_at)
),
months AS (
    SELECT generate_series(DATE '2025-01-01', DATE '2025-06-01', INTERVAL '1 month')::date AS month
),
grid AS (
    SELECT f.feature, m.month, COALESCE(c.users, 0) AS users
    FROM (SELECT DISTINCT feature FROM monthly) f
    CROSS JOIN months m
    LEFT JOIN monthly c ON c.feature = f.feature AND c.month = m.month
),
compared AS (
    SELECT feature, month, users,
           COALESCE(LAG(users) OVER (PARTITION BY feature ORDER BY month), 0) AS prev_users
    FROM grid
)
SELECT feature,
       MAX(users) FILTER (WHERE month = DATE '2025-06-01') AS june_users
FROM compared
GROUP BY feature
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
ORDER BY june_users DESC, feature;
