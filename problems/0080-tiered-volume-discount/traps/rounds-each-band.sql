-- Rounds each band's discount to cents and then adds the bands up, instead of rounding once per line: the cents drift.
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           COALESCE(SUM(ROUND((LEAST(l.quantity, t.to_unit) - t.from_unit + 1)
                              * l.unit_price * t.discount_pct / 100, 2)), 0) AS discount
    FROM trade_lines l
    LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity
    GROUP BY l.line_id, l.quantity, l.unit_price
)
SELECT line_id,
       quantity,
       list_total,
       discount,
       list_total - discount AS net_total
FROM per_line;
