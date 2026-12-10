-- Joins the tiers with an inner join: a line too small to reach any tier has no match and disappears instead of showing a 0 discount.
WITH per_line AS (
    SELECT l.line_id,
           l.quantity,
           l.quantity * l.unit_price AS list_total,
           ROUND(SUM((LEAST(l.quantity, t.to_unit) - t.from_unit + 1)
                     * l.unit_price * t.discount_pct / 100), 2) AS discount
    FROM trade_lines l
    JOIN volume_tiers t ON t.from_unit <= l.quantity
    GROUP BY l.line_id, l.quantity, l.unit_price
)
SELECT line_id,
       quantity,
       list_total,
       discount,
       list_total - discount AS net_total
FROM per_line;
