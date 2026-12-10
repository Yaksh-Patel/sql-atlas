-- Looks up the first and latest delivered amounts with correlated subqueries that sort the customer's delivered orders and take one row.
SELECT o.order_id,
       o.customer_id,
       o.ordered_at,
       o.amount,
       f.first_amount,
       l.latest_amount,
       o.amount - f.first_amount AS change_from_first
FROM orders o
CROSS JOIN LATERAL (
    SELECT x.amount AS first_amount
    FROM orders x
    WHERE x.customer_id = o.customer_id AND x.status = 'delivered'
    ORDER BY x.ordered_at, x.order_id
    LIMIT 1
) f
CROSS JOIN LATERAL (
    SELECT x.amount AS latest_amount
    FROM orders x
    WHERE x.customer_id = o.customer_id AND x.status = 'delivered'
    ORDER BY x.ordered_at DESC, x.order_id DESC
    LIMIT 1
) l
WHERE o.status = 'delivered'
  AND o.ordered_at >= TIMESTAMP '2025-01-01 00:00:00'
  AND o.ordered_at <  TIMESTAMP '2025-07-01 00:00:00';
