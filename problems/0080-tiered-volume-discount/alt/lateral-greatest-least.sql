-- Sums the discount over every tier in a LATERAL subquery, clamping each band's unit count at zero with GREATEST, the way a tax bracket table is applied; an aggregate with no GROUP BY always returns one row, so lines below every tier keep a 0 discount.
SELECT l.line_id,
       l.quantity,
       l.quantity * l.unit_price AS list_total,
       d.discount,
       l.quantity * l.unit_price - d.discount AS net_total
FROM trade_lines l
CROSS JOIN LATERAL (
    SELECT ROUND(COALESCE(SUM(
               GREATEST(LEAST(l.quantity, t.to_unit) - t.from_unit + 1, 0) * t.discount_pct
           ), 0) * l.unit_price / 100, 2) AS discount
    FROM volume_tiers t
) d;
