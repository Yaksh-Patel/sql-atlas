-- Works out each supplier's place as one plus the number of suppliers in its category that beat it on sales, then units, then a lower id: a correlated count instead of a window function.
WITH supplier_sales AS (
    SELECT p.category, p.supplier_id,
           SUM(oi.quantity * oi.unit_price) AS sales,
           SUM(oi.quantity)                 AS units
    FROM order_items oi
    JOIN orders o   ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status IN ('shipped', 'delivered')
      AND EXTRACT(YEAR FROM o.ordered_at) = 2024
    GROUP BY p.category, p.supplier_id
),
placed AS (
    SELECT s.*,
           1 + (SELECT COUNT(*)
                FROM supplier_sales b
                WHERE b.category = s.category
                  AND (b.sales > s.sales
                       OR (b.sales = s.sales AND b.units > s.units)
                       OR (b.sales = s.sales AND b.units = s.units AND b.supplier_id < s.supplier_id))) AS place
    FROM supplier_sales s
)
SELECT category, place, supplier_id, sales, units
FROM placed
WHERE place <= 3
ORDER BY category, place;
