-- Moves the status test inside the sums instead of filtering first, so a supplier whose 2024 orders all failed still gets a row with 0.00 sales and can take a place in a small category.
WITH supplier_sales AS (
    SELECT p.category,
           p.supplier_id,
           SUM(CASE WHEN o.status IN ('shipped', 'delivered') THEN oi.quantity * oi.unit_price ELSE 0 END) AS sales,
           SUM(CASE WHEN o.status IN ('shipped', 'delivered') THEN oi.quantity ELSE 0 END)                 AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.ordered_at >= '2024-01-01'
      AND o.ordered_at <  '2025-01-01'
    GROUP BY p.category, p.supplier_id
)
SELECT category, place, supplier_id, sales, units
FROM (
    SELECT category, supplier_id, sales, units,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC, units DESC, supplier_id) AS place
    FROM supplier_sales
) placed
WHERE place <= 3
ORDER BY category, place;
