-- Joins each order to its band with BETWEEN band_from AND band_from + 25: BETWEEN includes both ends, so an order of exactly 25.00 is counted in 0-25 and again in 25-50.
SELECT CASE WHEN b.band_from = 200 THEN '200+'
            ELSE b.band_from || '-' || (b.band_from + 25)
       END AS band,
       COUNT(o.order_id) AS orders
FROM generate_series(0, 200, 25) AS b (band_from)
LEFT JOIN orders o
       ON o.amount BETWEEN b.band_from AND b.band_from + 25
       OR (b.band_from = 200 AND o.amount > 200)
GROUP BY b.band_from
ORDER BY b.band_from;
