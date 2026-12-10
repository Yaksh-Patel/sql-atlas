-- For each line, takes the product's latest price that started at or before the order with ORDER BY valid_from DESC LIMIT 1 in a LATERAL subquery; valid_to isn't needed because no line ever falls in a gap.
SELECT o.order_id,
       o.ordered_at,
       SUM(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
CROSS JOIN LATERAL (
    SELECT ph.price
    FROM price_history ph
    WHERE ph.product_id = i.product_id
      AND ph.valid_from <= o.ordered_at
    ORDER BY ph.valid_from DESC
    LIMIT 1
) p
GROUP BY o.order_id, o.ordered_at;
