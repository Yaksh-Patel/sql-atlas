-- Prices every line at the product's current price (the row with valid_to NULL), not the price when the order was placed; lines of products no longer sold drop out.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND p.valid_to IS NULL
GROUP BY o.order_id, o.ordered_at;
