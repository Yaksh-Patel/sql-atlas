-- Filters to the first half of 2025 in the same WHERE as the window: windows run after WHERE, so "first" and "latest" only see orders inside the period.
SELECT order_id, customer_id, ordered_at, amount,
       FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS first_amount,
       LAST_VALUE(amount)  OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id
                                 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS latest_amount,
       amount - FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS change_from_first
FROM orders
WHERE status = 'delivered'
  AND ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
