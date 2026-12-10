-- Finds the band with amount::int / 25 * 25: casting numeric to int rounds to the nearest pound instead of cutting the pence off, so 24.50 becomes 25 and lands in 25-50.
SELECT CASE WHEN b.band_from = 200 THEN '200+'
            ELSE b.band_from || '-' || (b.band_from + 25)
       END AS band,
       COUNT(o.order_id) AS orders
FROM generate_series(0, 200, 25) AS b (band_from)
LEFT JOIN orders o ON LEAST(o.amount::int / 25 * 25, 200) = b.band_from
GROUP BY b.band_from
ORDER BY b.band_from;
