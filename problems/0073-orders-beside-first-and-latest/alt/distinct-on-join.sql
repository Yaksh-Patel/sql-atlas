-- Picks each customer's first and latest delivered order with DISTINCT ON (one row per customer), then joins both back to the period's delivered orders.
WITH first_order AS (
    SELECT DISTINCT ON (customer_id) customer_id, amount
    FROM orders
    WHERE status = 'delivered'
    ORDER BY customer_id, ordered_at, order_id
),
latest_order AS (
    SELECT DISTINCT ON (customer_id) customer_id, amount
    FROM orders
    WHERE status = 'delivered'
    ORDER BY customer_id, ordered_at DESC, order_id DESC
)
SELECT o.order_id,
       o.customer_id,
       o.ordered_at,
       o.amount,
       f.amount AS first_amount,
       l.amount AS latest_amount,
       o.amount - f.amount AS change_from_first
FROM orders o
JOIN first_order f  ON f.customer_id = o.customer_id
JOIN latest_order l ON l.customer_id = o.customer_id
WHERE o.status = 'delivered'
  AND o.ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND o.ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
