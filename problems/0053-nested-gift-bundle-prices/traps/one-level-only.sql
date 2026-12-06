-- No recursion: prices each direct component at its own list_price, so a nested bundle counts at what it sells for instead of what is inside it.
SELECT b.product_id AS bundle_id,
       b.name,
       CASE WHEN COUNT(bc.component_id) > COUNT(p.list_price) THEN NULL
            ELSE COALESCE(SUM(bc.quantity * p.list_price), 0)
       END AS contents_price
FROM products b
LEFT JOIN bundle_components bc ON bc.bundle_id = b.product_id
LEFT JOIN products p ON p.product_id = bc.component_id
WHERE b.kind = 'bundle'
GROUP BY b.product_id, b.name;
