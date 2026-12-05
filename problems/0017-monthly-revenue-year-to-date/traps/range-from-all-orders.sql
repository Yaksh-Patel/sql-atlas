-- Takes the month range from every order, so months before the first or after the last delivered order show up with 0.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
),
calendar AS (
    SELECT generate_series(date_trunc('month', MIN(ordered_at)), date_trunc('month', MAX(ordered_at)),
                           interval '1 month') AS month
    FROM orders
),
filled AS (
    SELECT c.month, COALESCE(m.revenue, 0) AS revenue
    FROM calendar c LEFT JOIN monthly m ON m.month = c.month
)
SELECT month::date AS month, revenue,
       SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) AS ytd_revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
FROM filled
ORDER BY month;
