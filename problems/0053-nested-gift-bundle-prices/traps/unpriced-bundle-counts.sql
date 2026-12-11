-- Checks every component for a missing price, nested bundles included, so a bundle with no list_price of its own makes its parent unknown.
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units, 1 AS depth
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity, c.depth + 1
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
)
, items AS (
    SELECT c.bundle_id, c.component_id AS item_id, c.units, c.depth, p.list_price, p.kind
    FROM contents c JOIN products p ON p.product_id = c.component_id
    WHERE true
)
SELECT b.product_id AS bundle_id, b.name,
       CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL ELSE COALESCE(SUM(i.units * i.list_price) FILTER (WHERE i.kind = 'item'), 0) END AS contents_price
FROM products b LEFT JOIN items i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
