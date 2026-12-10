-- Counts orders instead of customers, so a buyer with three orders in a month counts three times.
WITH first_orders AS (
    SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
    FROM orders
    GROUP BY customer_id
)
SELECT date_trunc('month', o.ordered_at)::date AS order_month,
       COUNT(*) FILTER (WHERE date_trunc('month', o.ordered_at)::date = f.first_month) AS new_buyers,
       COUNT(*) FILTER (WHERE date_trunc('month', o.ordered_at)::date > f.first_month) AS returning_buyers
FROM orders o
JOIN first_orders f ON f.customer_id = o.customer_id
WHERE o.ordered_at >= '2025-01-01' AND o.ordered_at < '2026-01-01'
GROUP BY 1
ORDER BY 1;
