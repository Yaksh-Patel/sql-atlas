-- Counts a band's units as LEAST(quantity, to_unit) - from_unit, forgetting that both ends are included: every band is one unit short.
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           ROUND(COALESCE(SUM((LEAST(l.quantity, t.to_unit) - t.from_unit)
                              * l.unit_price * t.discount_pct / 100), 0), 2) AS discount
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
