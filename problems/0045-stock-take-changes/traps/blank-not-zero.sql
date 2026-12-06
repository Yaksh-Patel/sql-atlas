-- Uses IS DISTINCT FROM but never turns a blank quantity into 0: an item left blank last time and counted as 0 now is reported as changed, and blank totals show as NULL.
WITH prev AS (
    SELECT upper(trim(item_code)) AS item_code, SUM(quantity) AS quantity
    FROM previous_count GROUP BY 1
),
latest AS (
    SELECT upper(trim(item_code)) AS item_code, SUM(quantity) AS quantity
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
WHERE p.quantity IS DISTINCT FROM l.quantity;
