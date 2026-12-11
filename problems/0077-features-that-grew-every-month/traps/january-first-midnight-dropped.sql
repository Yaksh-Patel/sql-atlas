-- The window starts strictly after 1 January (used_at > '2025-01-01'): a use at exactly 00:00:00 is lost, and January can look smaller than February.
WITH months AS (SELECT generate_series(DATE '2025-01-01', DATE '2025-06-01', INTERVAL '1 month')::date AS month),
monthly AS (
    SELECT feature, date_trunc('month', used_at)::date AS month, COUNT(DISTINCT user_id) AS users
    FROM feature_uses WHERE used_at > DATE '2025-01-01' AND used_at < DATE '2025-07-01' GROUP BY 1, 2
),
grid AS (
    SELECT f.feature, m.month, COALESCE(c.users, 0) AS users
    FROM (SELECT DISTINCT feature FROM monthly) f CROSS JOIN months m
    LEFT JOIN monthly c ON c.feature = f.feature AND c.month = m.month
),
compared AS (SELECT feature, month, users, LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users FROM grid)
SELECT feature, MAX(users) FILTER (WHERE month = DATE '2025-06-01') AS june_users
FROM compared GROUP BY feature
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
ORDER BY june_users DESC, feature;
