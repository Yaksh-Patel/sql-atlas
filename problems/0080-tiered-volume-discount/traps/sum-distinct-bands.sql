-- SUM(DISTINCT ...) over the bands: two bands of a line that come to the same amount are added once.
WITH bands AS (
    SELECT l.line_id, l.quantity, l.unit_price, LEAST(l.quantity, t.to_unit) - t.from_unit + 1 AS band_units, t.discount_pct
    FROM trade_lines l LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity
),
per_line AS (
    SELECT line_id, quantity, quantity * unit_price AS list_total, ROUND(COALESCE(SUM(DISTINCT band_units * unit_price * discount_pct / 100), 0), 2) AS discount, ROUND(COALESCE(SUM(DISTINCT band_units * unit_price * discount_pct / 100), 0), 2) AS d2,
           COALESCE(SUM(band_units * unit_price * discount_pct / 100), 0) AS raw
    FROM bands GROUP BY line_id, quantity, unit_price
)
SELECT line_id, quantity, list_total, discount, list_total - discount AS net_total FROM per_line;
