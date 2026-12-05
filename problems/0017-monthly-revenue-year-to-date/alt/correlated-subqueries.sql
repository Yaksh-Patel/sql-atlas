-- Without window functions: correlated subqueries for the year-to-date total and the previous month.
WITH monthly AS (
    SELECT date_trunc('month', ordered_at) AS month, SUM(amount) AS revenue
    FROM orders
    WHERE status = 'delivered'
    GROUP BY 1
),
filled AS (
    SELECT gs.month, COALESCE(m.revenue, 0) AS revenue
    FROM generate_series((SELECT MIN(month) FROM monthly), (SELECT MAX(month) FROM monthly),
                         interval '1 month') AS gs (month)
    LEFT JOIN monthly m ON m.month = gs.month
)
SELECT f.month::date AS month,
       f.revenue,
       (SELECT SUM(e.revenue) FROM filled e
         WHERE e.month <= f.month AND e.month >= date_trunc('year', f.month)) AS ytd_revenue,
       f.revenue - (SELECT p.revenue FROM filled p
                     WHERE p.month = f.month - interval '1 month') AS change_from_prev_month
FROM filled f
ORDER BY f.month;
