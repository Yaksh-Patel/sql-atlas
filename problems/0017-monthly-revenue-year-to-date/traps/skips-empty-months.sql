-- Works from the monthly totals alone: a month with no delivered orders is missing, and LAG then compares with an older month.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(amount) AS revenue
    FROM orders WHERE status = 'delivered' GROUP BY 1
)
SELECT month::date AS month, revenue,
       SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) AS ytd_revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
FROM monthly
ORDER BY month;
