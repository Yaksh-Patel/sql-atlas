WITH first_orders AS (
    -- Each customer's first month, from all their orders: no date filter here.
    SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
    FROM orders
    GROUP BY customer_id
),
buyers AS (
    -- One row per customer per month of 2025 in which they ordered.
    SELECT DISTINCT customer_id, date_trunc('month', ordered_at)::date AS order_month
    FROM orders
    WHERE ordered_at >= '2025-01-01' AND ordered_at < '2026-01-01'
)
SELECT b.order_month,
       COUNT(*) FILTER (WHERE b.order_month = f.first_month) AS new_buyers,
       COUNT(*) FILTER (WHERE b.order_month > f.first_month) AS returning_buyers
FROM buyers b
JOIN first_orders f ON f.customer_id = b.customer_id
GROUP BY b.order_month
ORDER BY b.order_month;
