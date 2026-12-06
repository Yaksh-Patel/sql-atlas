WITH RECURSIVE contents AS (
    -- Each bundle's own components, with how many of each one bundle holds.
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    -- Open a nested bundle: its components, times how many of it the top bundle holds.
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
),
items AS (
    -- Keep only the items; nested bundles were opened above and add nothing themselves.
    SELECT c.bundle_id, c.component_id AS item_id, c.units, p.list_price
    FROM contents c
    JOIN products p ON p.product_id = c.component_id
    WHERE p.kind = 'item'
)
SELECT b.product_id AS bundle_id,
       b.name,
       CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL     -- an unpriced item inside
            ELSE COALESCE(SUM(i.units * i.list_price), 0)              -- 0 when there are no items
       END AS contents_price
FROM products b
LEFT JOIN items i ON i.bundle_id = b.product_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
