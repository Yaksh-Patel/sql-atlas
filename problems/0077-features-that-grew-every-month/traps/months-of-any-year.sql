-- Picks January to June by month number alone, so uses from the first half of 2024 are mixed into the 2025 months.
WITH months AS (
    SELECT generate_series(1, 6) AS month
),
monthly AS (
    SELECT feature,
           EXTRACT(MONTH FROM used_at)::int AS month,
           COUNT(DISTINCT user_id) AS users
    FROM feature_uses
    WHERE EXTRACT(MONTH FROM used_at) BETWEEN 1 AND 6
    GROUP BY feature, EXTRACT(MONTH FROM used_at)
),
grid AS (
    SELECT f.feature, m.month, COALESCE(c.users, 0) AS users
    FROM (SELECT DISTINCT feature FROM monthly) f
    CROSS JOIN months m
    LEFT JOIN monthly c ON c.feature = f.feature AND c.month = m.month
),
compared AS (
    SELECT feature, month, users,
           LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users
    FROM grid
)
SELECT feature,
       MAX(users) FILTER (WHERE month = 6) AS june_users
FROM compared
GROUP BY feature
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
ORDER BY june_users DESC, feature;
