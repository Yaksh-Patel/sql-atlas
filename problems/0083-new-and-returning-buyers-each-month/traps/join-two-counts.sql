-- Counts new buyers by first month and returning buyers by order month separately, then INNER JOINs the two counts, so a month with no new buyers (or no returning ones) disappears.
WITH first_orders AS (
    SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
    FROM orders
    GROUP BY customer_id
),
new_counts AS (
    SELECT first_month AS order_month, COUNT(*) AS new_buyers
    FROM first_orders
    WHERE first_month >= '2025-01-01' AND first_month < '2026-01-01'
    GROUP BY first_month
),
returning_counts AS (
    SELECT date_trunc('month', o.ordered_at)::date AS order_month,
           COUNT(DISTINCT o.customer_id) AS returning_buyers
    FROM orders o
    JOIN first_orders f ON f.customer_id = o.customer_id
    WHERE o.ordered_at >= '2025-01-01' AND o.ordered_at < '2026-01-01'
      AND date_trunc('month', o.ordered_at)::date > f.first_month
    GROUP BY 1
)
SELECT n.order_month, n.new_buyers, r.returning_buyers
FROM new_counts n
JOIN returning_counts r ON r.order_month = n.order_month
ORDER BY n.order_month;
