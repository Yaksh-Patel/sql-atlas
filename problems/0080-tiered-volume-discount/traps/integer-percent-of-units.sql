-- Multiplies the band's units by the percent and divides by 100 before bringing in the price: both are integers, so the division truncates (40 units at 4% become 1 unit's worth, not 1.6).
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           ROUND(COALESCE(SUM((LEAST(l.quantity, t.to_unit) - t.from_unit + 1)
                              * t.discount_pct / 100 * l.unit_price), 0), 2) AS discount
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
