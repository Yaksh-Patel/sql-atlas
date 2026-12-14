-- Leaves out the year, so orders from 2023 and 2025 count as well.
WITH supplier_sales AS (
    SELECT p.category,
           p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity) AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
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
