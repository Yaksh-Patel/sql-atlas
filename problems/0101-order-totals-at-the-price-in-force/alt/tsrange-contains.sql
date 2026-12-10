-- Turns each period into a half-open tsrange (a NULL upper bound means no end) and joins with the containment operator @>.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND tsrange(p.valid_from, p.valid_to, '[)') @> o.ordered_at
GROUP BY o.order_id, o.ordered_at;
