-- Filters the FULL JOIN with p.quantity <> l.quantity: for an added or removed item one side is NULL, the test is NULL, and WHERE drops the row, so the join acts as an inner join.
WITH prev AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM previous_count GROUP BY 1
),
latest AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM latest_count GROUP BY 1
)
SELECT COALESCE(p.item_code, l.item_code) AS item_code,
       CASE WHEN p.item_code IS NULL THEN 'added'
            WHEN l.item_code IS NULL THEN 'removed'
            ELSE 'changed'
       END AS status,
       p.quantity AS previous_quantity,
       l.quantity AS current_quantity
FROM prev p
FULL JOIN latest l ON l.item_code = p.item_code
WHERE p.quantity <> l.quantity;
