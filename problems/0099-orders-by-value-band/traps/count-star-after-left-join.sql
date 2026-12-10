-- Counts with COUNT(*) after the LEFT JOIN: an empty band still has its one row of NULLs, so it shows 1 instead of 0.
SELECT CASE WHEN b.band_from = 200 THEN '200+'
            ELSE b.band_from || '-' || (b.band_from + 25)
       END AS band,
       COUNT(*) AS orders
FROM generate_series(0, 200, 25) AS b (band_from)
LEFT JOIN orders o ON LEAST(floor(o.amount / 25) * 25, 200) = b.band_from
GROUP BY b.band_from
ORDER BY b.band_from;
