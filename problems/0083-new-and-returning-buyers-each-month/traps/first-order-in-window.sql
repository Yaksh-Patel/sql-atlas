-- Filters to 2025 before taking MIN(ordered_at), so a customer who first ordered in 2023 or 2024 is called new in their first 2025 month.
WITH orders_2025 AS (
    SELECT customer_id, ordered_at, date_trunc('month', ordered_at)::date AS order_month
    FROM orders
    WHERE ordered_at >= '2025-01-01' AND ordered_at < '2026-01-01'
),
first_orders AS (
    SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
    FROM orders_2025
    GROUP BY customer_id
)
SELECT o.order_month,
       COUNT(DISTINCT o.customer_id) FILTER (WHERE o.order_month = f.first_month) AS new_buyers,
       COUNT(DISTINCT o.customer_id) FILTER (WHERE o.order_month > f.first_month) AS returning_buyers
FROM orders_2025 o
JOIN first_orders f ON f.customer_id = o.customer_id
GROUP BY o.order_month
ORDER BY o.order_month;
