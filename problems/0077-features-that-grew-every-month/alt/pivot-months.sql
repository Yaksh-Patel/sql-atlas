-- Counts each month's distinct users in its own column with COUNT(DISTINCT …) FILTER (an empty month gives 0), then compares neighbouring columns.
WITH by_month AS (
    SELECT feature,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at < DATE '2025-02-01') AS jan,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at >= DATE '2025-02-01' AND used_at < DATE '2025-03-01') AS feb,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at >= DATE '2025-03-01' AND used_at < DATE '2025-04-01') AS mar,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at >= DATE '2025-04-01' AND used_at < DATE '2025-05-01') AS apr,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at >= DATE '2025-05-01' AND used_at < DATE '2025-06-01') AS may,
           COUNT(DISTINCT user_id) FILTER (WHERE used_at >= DATE '2025-06-01') AS jun
    FROM feature_uses
    WHERE used_at >= DATE '2025-01-01'
      AND used_at <  DATE '2025-07-01'
    GROUP BY feature
)
SELECT feature, jun AS june_users
FROM by_month
WHERE feb > jan AND mar > feb AND apr > mar AND may > apr AND jun > may
ORDER BY june_users DESC, feature;
