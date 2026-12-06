-- Starts a walk at every bundle itself (one of it, so no bundle is lost), opens components level by level, then adds up only the item rows.
WITH RECURSIVE walk AS (
    SELECT product_id AS bundle_id, product_id AS node_id, 1 AS units
    FROM products
    WHERE kind = 'bundle'
    UNION ALL
    SELECT w.bundle_id, bc.component_id, w.units * bc.quantity
    FROM walk w
    JOIN bundle_components bc ON bc.bundle_id = w.node_id
)
SELECT w.bundle_id,
       b.name,
       CASE WHEN bool_or(p.kind = 'item' AND p.list_price IS NULL) THEN NULL
            ELSE COALESCE(SUM(w.units * p.list_price) FILTER (WHERE p.kind = 'item'), 0)
       END AS contents_price
FROM walk w
JOIN products b ON b.product_id = w.bundle_id
JOIN products p ON p.product_id = w.node_id
GROUP BY w.bundle_id, b.name;
