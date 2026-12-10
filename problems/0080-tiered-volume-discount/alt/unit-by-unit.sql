-- Expands each line into one row per unit with generate_series, gives each unit the discount of the tier its number falls in (or none), and adds the units back up.
WITH units AS (
    SELECT l.line_id, l.quantity, l.unit_price, u.n
    FROM trade_lines l
    CROSS JOIN LATERAL generate_series(1, l.quantity) AS u(n)
)
SELECT u.line_id,
       u.quantity,
       u.quantity * u.unit_price AS list_total,
       ROUND(SUM(u.unit_price * COALESCE(t.discount_pct, 0) / 100), 2) AS discount,
       u.quantity * u.unit_price
         - ROUND(SUM(u.unit_price * COALESCE(t.discount_pct, 0) / 100), 2) AS net_total
FROM units u
LEFT JOIN volume_tiers t
       ON u.n >= t.from_unit
      AND (u.n <= t.to_unit OR t.to_unit IS NULL)
GROUP BY u.line_id, u.quantity, u.unit_price;
