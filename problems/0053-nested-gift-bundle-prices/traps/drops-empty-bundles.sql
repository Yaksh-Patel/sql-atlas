-- Starts from the items found inside bundles with an inner join, so a bundle with no items anywhere inside it gets no row instead of 0.
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
)
SELECT b.product_id AS bundle_id,
       b.name,
       CASE WHEN COUNT(*) > COUNT(p.list_price) THEN NULL
            ELSE SUM(c.units * p.list_price)
       END AS contents_price
FROM contents c
JOIN products p ON p.product_id = c.component_id AND p.kind = 'item'
JOIN products b ON b.product_id = c.bundle_id
GROUP BY b.product_id, b.name;
