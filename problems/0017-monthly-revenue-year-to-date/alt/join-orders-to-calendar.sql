-- Builds the calendar from the first and last delivered order, LEFT JOINs orders by a half-open month range, and runs the windows over the grouped rows.
WITH bounds AS (
    SELECT date_trunc('month', MIN(ordered_at)) AS first_month,
           date_trunc('month', MAX(ordered_at)) AS last_month
    FROM orders
    WHERE status = 'delivered'
)
SELECT gs.month::date AS month,
       COALESCE(SUM(o.amount), 0) AS revenue,
       SUM(COALESCE(SUM(o.amount), 0))
           OVER (PARTITION BY EXTRACT(YEAR FROM gs.month) ORDER BY gs.month) AS ytd_revenue,
       COALESCE(SUM(o.amount), 0) - LAG(COALESCE(SUM(o.amount), 0)) OVER (ORDER BY gs.month)
           AS change_from_prev_month
FROM bounds b
CROSS JOIN generate_series(b.first_month, b.last_month, interval '1 month') AS gs (month)
LEFT JOIN orders o
       ON o.status = 'delivered'
      AND o.ordered_at >= gs.month
      AND o.ordered_at < gs.month + interval '1 month'
GROUP BY gs.month
ORDER BY gs.month;
