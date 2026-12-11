-- SUM(DISTINCT amount): two delivered orders of the same amount in a month count once.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(DISTINCT amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month') AS month FROM monthly
),
filled AS (
    SELECT c.month, COALESCE(m.revenue, 0) AS revenue
    FROM calendar c LEFT JOIN monthly m ON m.month = c.month
)
SELECT month::date AS month, revenue,
       SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) AS ytd_revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
FROM filled ORDER BY month;
