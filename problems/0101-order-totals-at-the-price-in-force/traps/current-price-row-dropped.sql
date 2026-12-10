-- Matches the period with ordered_at >= valid_from AND ordered_at < valid_to: for the current price valid_to is NULL, the comparison is never true, and lines at today's price drop out of the total (an order with only such lines disappears).
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at >= p.valid_from
 AND o.ordered_at < p.valid_to
GROUP BY o.order_id, o.ordered_at;
