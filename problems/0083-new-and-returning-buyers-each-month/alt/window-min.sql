-- Puts each customer's first order time on every order with MIN(...) OVER (PARTITION BY customer_id), then counts distinct customers per month with CASE.
WITH tagged AS (
    SELECT customer_id,
           ordered_at,
           date_trunc('month', ordered_at)::date AS order_month,
           date_trunc('month', MIN(ordered_at) OVER (PARTITION BY customer_id))::date AS first_month
    FROM orders
)
SELECT order_month,
       COUNT(DISTINCT CASE WHEN order_month = first_month THEN customer_id END) AS new_buyers,
       COUNT(DISTINCT CASE WHEN order_month > first_month THEN customer_id END) AS returning_buyers
FROM tagged
WHERE ordered_at >= '2025-01-01' AND ordered_at < '2026-01-01'
GROUP BY order_month
ORDER BY order_month;
