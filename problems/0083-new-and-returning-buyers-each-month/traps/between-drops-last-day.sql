-- Picks 2025 with BETWEEN '2025-01-01' AND '2025-12-31', which stops at midnight starting 31 December and loses that day's orders.
WITH first_orders AS (
    SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
    FROM orders
    GROUP BY customer_id
),
buyers AS (
    SELECT DISTINCT customer_id, date_trunc('month', ordered_at)::date AS order_month
    FROM orders
    WHERE ordered_at BETWEEN '2025-01-01' AND '2025-12-31'
)
SELECT b.order_month,
       COUNT(*) FILTER (WHERE b.order_month = f.first_month) AS new_buyers,
       COUNT(*) FILTER (WHERE b.order_month > f.first_month) AS returning_buyers
FROM buyers b
JOIN first_orders f ON f.customer_id = b.customer_id
GROUP BY b.order_month
ORDER BY b.order_month;
