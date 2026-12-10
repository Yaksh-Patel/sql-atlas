-- Labels each order new (it is the customer's first order) or returning (any later order), so a new buyer who orders twice in their first month is counted in both columns.
WITH tagged AS (
    SELECT customer_id,
           ordered_at,
           ordered_at = MIN(ordered_at) OVER (PARTITION BY customer_id) AS is_first_order
    FROM orders
)
SELECT date_trunc('month', ordered_at)::date AS order_month,
       COUNT(DISTINCT customer_id) FILTER (WHERE is_first_order) AS new_buyers,
       COUNT(DISTINCT customer_id) FILTER (WHERE NOT is_first_order) AS returning_buyers
FROM tagged
WHERE ordered_at >= '2025-01-01' AND ordered_at < '2026-01-01'
GROUP BY 1
ORDER BY 1;
