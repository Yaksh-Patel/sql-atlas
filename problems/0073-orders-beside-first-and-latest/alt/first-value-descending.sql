-- Reads the latest amount with a second FIRST_VALUE over the same customer sorted newest first, so the default frame is never a problem.
WITH delivered AS (
    SELECT order_id,
           customer_id,
           ordered_at,
           amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id
                                     ORDER BY ordered_at, order_id) AS first_amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id
                                     ORDER BY ordered_at DESC, order_id DESC) AS latest_amount
    FROM orders
    WHERE status = 'delivered'
)
SELECT order_id, customer_id, ordered_at, amount, first_amount, latest_amount,
       amount - first_amount AS change_from_first
FROM delivered
WHERE ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
