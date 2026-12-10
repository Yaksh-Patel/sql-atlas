-- Writes the period test as ordered_at >= valid_from AND ordered_at < valid_to OR valid_to IS NULL: AND binds tighter than OR, so the current price also matches orders placed before it started and those lines are counted twice.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p ON p.product_id = i.product_id
WHERE o.ordered_at >= p.valid_from AND o.ordered_at < p.valid_to OR p.valid_to IS NULL
GROUP BY o.order_id, o.ordered_at;
