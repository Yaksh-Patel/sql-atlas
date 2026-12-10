-- Rounds the amount down to its band start without capping it at 200: an order of 230.00 starts at 225, which matches none of the nine bands, so the 200+ band only counts orders from 200.00 to 224.99.
SELECT CASE WHEN b.band_from = 200 THEN '200+'
            ELSE b.band_from || '-' || (b.band_from + 25)
       END AS band,
       COUNT(o.order_id) AS orders
FROM generate_series(0, 200, 25) AS b (band_from)
LEFT JOIN orders o ON floor(o.amount / 25) * 25 = b.band_from
GROUP BY b.band_from
ORDER BY b.band_from;
