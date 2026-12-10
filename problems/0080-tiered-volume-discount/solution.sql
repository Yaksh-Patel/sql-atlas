WITH bands AS (
    -- One row per line per tier the line reaches; a line below every tier keeps one row of NULLs.
    SELECT l.line_id,
           l.quantity,
           l.unit_price,
           LEAST(l.quantity, t.to_unit) - t.from_unit + 1 AS band_units,
           t.discount_pct
    FROM trade_lines l
    LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity
),
per_line AS (
    SELECT line_id,
           quantity,
           quantity * unit_price AS list_total,
           ROUND(COALESCE(SUM(band_units * unit_price * discount_pct / 100), 0), 2) AS discount
    FROM bands
    GROUP BY line_id, quantity, unit_price
)
SELECT line_id,
       quantity,
       list_total,
       discount,
       list_total - discount AS net_total
FROM per_line;
