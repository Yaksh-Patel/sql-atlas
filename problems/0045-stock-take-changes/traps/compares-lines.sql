-- Cleans the codes but compares line by line instead of adding up each item's lines: an item kept on two shelves is joined pair by pair and gives several rows.
WITH prev AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(quantity, 0) AS quantity
    FROM previous_count
),
latest AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(quantity, 0) AS quantity
    FROM latest_count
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
WHERE p.quantity IS DISTINCT FROM l.quantity;
