-- Caps a band with CASE WHEN quantity <= to_unit ... ELSE to_unit - from_unit + 1: for the open top tier to_unit is NULL, the ELSE gives NULL, SUM skips it and those units get no discount.
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           ROUND(COALESCE(SUM(CASE WHEN l.quantity <= t.to_unit
                                   THEN l.quantity - t.from_unit + 1
                                   ELSE t.to_unit - t.from_unit + 1
                              END * l.unit_price * t.discount_pct / 100), 0), 2) AS discount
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
