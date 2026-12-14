-- For each category, a LATERAL subquery sorts its suppliers by sales, units and id and keeps the first three with LIMIT.
WITH supplier_sales AS (
    SELECT p.category, p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity)                 AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND o.ordered_at >= '2024-01-01'
      AND o.ordered_at <  '2025-01-01'
    GROUP BY p.category, p.supplier_id
)
SELECT c.category, top.place, top.supplier_id, top.sales, top.units
FROM (SELECT DISTINCT category FROM supplier_sales) c
CROSS JOIN LATERAL (
    SELECT s.supplier_id, s.sales, s.units,
           ROW_NUMBER() OVER (ORDER BY s.sales DESC, s.units DESC, s.supplier_id) AS place
    FROM supplier_sales s
    WHERE s.category = c.category
    ORDER BY s.sales DESC, s.units DESC, s.supplier_id
    LIMIT 3
) top
ORDER BY c.category, top.place;
