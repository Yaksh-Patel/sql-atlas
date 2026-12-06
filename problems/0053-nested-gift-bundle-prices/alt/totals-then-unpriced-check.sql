-- Sums the items per bundle and lists the bundles holding an unpriced item in two CTEs, then LEFT JOINs every bundle to the sums, with COALESCE for empty bundles and IN for the unpriced ones.
WITH RECURSIVE contents AS (
    SELECT bundle_id, component_id, quantity AS units
    FROM bundle_components
    UNION ALL
    SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
    FROM contents c
    JOIN bundle_components bc ON bc.bundle_id = c.component_id
),
item_rows AS (
    SELECT c.bundle_id, c.units, p.list_price
    FROM contents c
    JOIN products p ON p.product_id = c.component_id
    WHERE p.kind = 'item'
),
totals AS (
    SELECT bundle_id, SUM(units * list_price) AS total
    FROM item_rows
    GROUP BY bundle_id
),
unpriced AS (
    SELECT DISTINCT bundle_id
    FROM item_rows
    WHERE list_price IS NULL
)
SELECT b.product_id AS bundle_id,
       b.name,
       CASE WHEN b.product_id IN (SELECT bundle_id FROM unpriced) THEN NULL
            ELSE COALESCE(t.total, 0)
       END AS contents_price
FROM products b
LEFT JOIN totals t ON t.bundle_id = b.product_id
WHERE b.kind = 'bundle';
