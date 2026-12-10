-- Uses BETWEEN valid_from AND valid_to (an open end treated as far in the future): BETWEEN includes both ends, so an order at the exact moment of a price change matches the old and the new price and the line is counted twice.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at BETWEEN p.valid_from AND COALESCE(p.valid_to, 'infinity')
GROUP BY o.order_id, o.ordered_at;
