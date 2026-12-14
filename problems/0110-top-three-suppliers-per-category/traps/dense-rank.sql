-- DENSE_RANK() on sales, as in the top-two-products problem: equal sales share a place and the places after them close up, so a category can return four or more suppliers.
WITH supplier_sales AS (
    SELECT p.category,
           p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity) AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND o.ordered_at >= '2024-01-01'
      AND o.ordered_at <  '2025-01-01'
    GROUP BY p.category, p.supplier_id
)
SELECT category, place, supplier_id, sales, units
FROM (
    SELECT category, supplier_id, sales, units,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY sales DESC) AS place
    FROM supplier_sales
) placed
WHERE place <= 3
ORDER BY category, place;
