SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
-- The one period of the product that contains the order's moment: start included, end not.
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at >= p.valid_from
 AND (p.valid_to IS NULL OR o.ordered_at < p.valid_to)
GROUP BY o.order_id, o.ordered_at;
