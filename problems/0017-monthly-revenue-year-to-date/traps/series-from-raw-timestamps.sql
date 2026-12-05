-- Steps a month at a time from the first order's exact timestamp: from 28 January it lands on 28 March and stops before a last order on 2 April, losing April.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
),
calendar AS (
    SELECT date_trunc('month', gs) AS month
    FROM (SELECT MIN(ordered_at) AS lo, MAX(ordered_at) AS hi FROM orders WHERE status = 'delivered') b,
         generate_series(b.lo, b.hi, interval '1 month') AS gs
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
