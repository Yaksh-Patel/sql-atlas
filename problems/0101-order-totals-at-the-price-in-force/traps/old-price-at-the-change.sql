-- Treats the period as starting just after valid_from and ending at valid_to included: an order at the exact moment of a change gets the old price instead of the new one.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at > p.valid_from
 AND (p.valid_to IS NULL OR o.ordered_at <= p.valid_to)
GROUP BY o.order_id, o.ordered_at;
