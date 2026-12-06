-- EXCEPT finds the codes on one count only and the (code, total) pairs that differ; UNION ALL stacks the three labelled lists, and LEFT JOINs add the totals.
WITH prev AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM previous_count
    GROUP BY 1
),
latest AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
    FROM latest_count
    GROUP BY 1
),
labelled AS (
    SELECT item_code, 'added' AS status
    FROM (SELECT item_code FROM latest EXCEPT SELECT item_code FROM prev) AS a
    UNION ALL
    SELECT item_code, 'removed'
    FROM (SELECT item_code FROM prev EXCEPT SELECT item_code FROM latest) AS r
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
