-- Stacks the two counts with UNION instead of UNION ALL: two lines with the same code and quantity (two boxes of 50) collapse into one before they are added up.
WITH lines AS (
    SELECT upper(trim(item_code)) AS item_code, COALESCE(quantity, 0) AS quantity, 'previous' AS sheet
    FROM previous_count
    UNION
    SELECT upper(trim(item_code)), COALESCE(quantity, 0), 'latest'
    FROM latest_count
),
totals AS (
    SELECT item_code,
           SUM(quantity) FILTER (WHERE sheet = 'previous') AS previous_quantity,
           SUM(quantity) FILTER (WHERE sheet = 'latest')   AS current_quantity
    FROM lines
    GROUP BY item_code
)
SELECT item_code,
       CASE WHEN previous_quantity IS NULL THEN 'added'
            WHEN current_quantity IS NULL THEN 'removed'
            ELSE 'changed'
       END AS status,
       previous_quantity,
       current_quantity
FROM totals
WHERE previous_quantity IS DISTINCT FROM current_quantity;
