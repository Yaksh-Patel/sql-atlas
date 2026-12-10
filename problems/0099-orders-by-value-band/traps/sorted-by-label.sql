-- Sorts by the band label: labels are text, so '100-125' comes before '25-50' and '200+' lands in the middle.
SELECT band, orders
FROM (
    SELECT CASE WHEN b.band_from = 200 THEN '200+'
                ELSE b.band_from || '-' || (b.band_from + 25)
           END AS band,
           COUNT(o.order_id) AS orders
    FROM generate_series(0, 200, 25) AS b (band_from)
    LEFT JOIN orders o ON LEAST(floor(o.amount / 25) * 25, 200) = b.band_from
    GROUP BY b.band_from
) t
ORDER BY band;
