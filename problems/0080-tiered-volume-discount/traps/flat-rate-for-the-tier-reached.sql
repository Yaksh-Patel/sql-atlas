-- Finds the tier the line's quantity falls in and applies its discount to every unit on the line, instead of each tier's discount to its own units only.
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           ROUND(l.quantity * l.unit_price * COALESCE(t.discount_pct, 0) / 100, 2) AS discount
    FROM trade_lines l
    LEFT JOIN volume_tiers t
           ON l.quantity >= t.from_unit
          AND (l.quantity <= t.to_unit OR t.to_unit IS NULL)
)
SELECT line_id,
       quantity,
       list_total,
       discount,
       list_total - discount AS net_total
FROM per_line;
