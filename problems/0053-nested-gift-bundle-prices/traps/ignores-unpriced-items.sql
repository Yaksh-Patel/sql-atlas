-- Plain SUM skips the NULL prices, so a bundle holding an unpriced item gets the price of the rest instead of NULL.
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
),
items AS (
    SELECT c.bundle_id, c.units, p.list_price
    FROM contents c
    JOIN products p ON p.product_id = c.component_id
    WHERE p.kind = 'item'
)
SELECT b.product_id AS bundle_id,
       b.name,
       COALESCE(SUM(i.units * i.list_price), 0) AS contents_price
FROM products b
LEFT JOIN items i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
