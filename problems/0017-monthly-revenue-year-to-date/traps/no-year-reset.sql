-- The running SUM never starts again in January, so it is a running total since the first month, not year to date.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
),
filled AS (
    SELECT c.month, COALESCE(m.revenue, 0) AS revenue
    FROM (SELECT generate_series(MIN(month), MAX(month), interval '1 month') AS month FROM monthly) c
    LEFT JOIN monthly m ON m.month = c.month
)
SELECT month::date AS month, revenue,
       SUM(revenue) OVER (ORDER BY month) AS ytd_revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
FROM filled
ORDER BY month;
