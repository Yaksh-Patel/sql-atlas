-- Carries only the last row's quantity down the walk instead of multiplying: 2 boxes of 5 cards count as 5 cards, not 10.
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
),
items AS (
    SELECT c.bundle_id, c.component_id AS item_id, c.units, p.list_price
    FROM contents c
    JOIN products p ON p.product_id = c.component_id
    WHERE p.kind = 'item'
)
SELECT b.product_id AS bundle_id,
       b.name,
       CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL
            ELSE COALESCE(SUM(i.units * i.list_price), 0)
       END AS contents_price
FROM products b
LEFT JOIN items i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
