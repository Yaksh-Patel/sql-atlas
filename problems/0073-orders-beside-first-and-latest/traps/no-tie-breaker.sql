-- Orders by ordered_at alone: when two delivered orders share the first or the latest moment, which one counts depends on the order the rows happen to come in, not on order_id.
WITH delivered AS (
    SELECT order_id, customer_id, ordered_at, amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at) AS first_amount,
           LAST_VALUE(amount)  OVER (PARTITION BY customer_id ORDER BY ordered_at
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS latest_amount
    FROM orders
    WHERE status = 'delivered'
)
SELECT order_id, customer_id, ordered_at, amount, first_amount, latest_amount,
       amount - first_amount AS change_from_first
FROM delivered
WHERE ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
