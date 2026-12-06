-- Runs EXCEPT the wrong way round for the one-sided items: previous EXCEPT latest is what was removed, not what was added, so the two labels are swapped.
WITH prev AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM previous_count GROUP BY 1
),
latest AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM latest_count GROUP BY 1
),
labelled AS (
    SELECT item_code, 'added' AS status
    FROM (SELECT item_code FROM prev EXCEPT SELECT item_code FROM latest) AS a
    UNION ALL
    SELECT item_code, 'removed'
    FROM (SELECT item_code FROM latest EXCEPT SELECT item_code FROM prev) AS r
    UNION ALL
    SELECT item_code, 'changed'
    FROM (
        SELECT item_code FROM (SELECT item_code, quantity FROM prev
                               EXCEPT
                               SELECT item_code, quantity FROM latest) AS differs
        INTERSECT
        SELECT item_code FROM latest
    ) AS c
)
SELECT x.item_code, x.status, p.quantity AS previous_quantity, l.quantity AS current_quantity
FROM labelled x
LEFT JOIN prev p ON p.item_code = x.item_code
LEFT JOIN latest l ON l.item_code = x.item_code;
