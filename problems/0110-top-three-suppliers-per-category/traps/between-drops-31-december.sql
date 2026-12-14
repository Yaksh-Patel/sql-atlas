-- Uses BETWEEN '2024-01-01' AND '2024-12-31', which stops at midnight at the start of 31 December and loses that day's orders.
WITH supplier_sales AS (
    SELECT p.category,
           p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity) AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND o.ordered_at BETWEEN '2024-01-01' AND '2024-12-31'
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
