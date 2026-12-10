-- Compares dates instead of timestamps (ordered_at::date against valid_from::date and valid_to::date): on the day of a change made at 09:30, an order placed at 08:00 already gets the new price.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at::date >= p.valid_from::date
 AND (p.valid_to IS NULL OR o.ordered_at::date < p.valid_to::date)
GROUP BY o.order_id, o.ordered_at;
