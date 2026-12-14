-- Totals each supplier over all its categories, then places it in every category it sells in with that combined figure.
WITH supplier_totals AS (
    SELECT p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity)                 AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND o.ordered_at >= '2024-01-01'
      AND o.ordered_at <  '2025-01-01'
    GROUP BY p.supplier_id
),
supplier_categories AS (
    SELECT DISTINCT p.category, p.supplier_id
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND o.ordered_at >= '2024-01-01'
      AND o.ordered_at <  '2025-01-01'
)
SELECT category, place, supplier_id, sales, units
FROM (
    SELECT sc.category, t.supplier_id, t.sales, t.units,
           ROW_NUMBER() OVER (PARTITION BY sc.category ORDER BY t.sales DESC, t.units DESC, t.supplier_id) AS place
    FROM supplier_categories sc
    JOIN supplier_totals t ON t.supplier_id = sc.supplier_id
) placed
WHERE place <= 3
ORDER BY category, place;
