-- Computes the window over all of the customer's orders and keeps only delivered rows afterwards, so a cancelled or returned order can be the "first" or "latest".
WITH every_order AS (
    SELECT order_id, customer_id, status, ordered_at, amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS first_amount,
           LAST_VALUE(amount)  OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS latest_amount
    FROM orders
)
SELECT order_id, customer_id, ordered_at, amount, first_amount, latest_amount,
       amount - first_amount AS change_from_first
FROM every_order
WHERE status = 'delivered'
  AND ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
