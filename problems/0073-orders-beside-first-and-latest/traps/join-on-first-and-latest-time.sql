-- Finds each customer's first and latest delivered ordered_at with MIN and MAX, then joins back on the timestamp: two delivered orders at the same moment both match, so rows are duplicated.
WITH bounds AS (
    SELECT customer_id, MIN(ordered_at) AS first_at, MAX(ordered_at) AS latest_at
    FROM orders
    WHERE status = 'delivered'
    GROUP BY customer_id
)
SELECT o.order_id, o.customer_id, o.ordered_at, o.amount,
       f.amount AS first_amount,
       l.amount AS latest_amount,
       o.amount - f.amount AS change_from_first
FROM orders o
JOIN bounds b ON b.customer_id = o.customer_id
JOIN orders f ON f.customer_id = b.customer_id AND f.ordered_at = b.first_at  AND f.status = 'delivered'
JOIN orders l ON l.customer_id = b.customer_id AND l.ordered_at = b.latest_at AND l.status = 'delivered'
WHERE o.status = 'delivered'
  AND o.ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND o.ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
