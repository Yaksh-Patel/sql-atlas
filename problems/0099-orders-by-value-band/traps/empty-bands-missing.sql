-- Groups the orders by their band with no list of bands to join to: a band with no orders has no rows, so it is missing instead of showing 0.
SELECT CASE WHEN band_from = 200 THEN '200+'
            ELSE band_from || '-' || (band_from + 25)
       END AS band,
       COUNT(*) AS orders
FROM (
    SELECT LEAST(floor(amount / 25) * 25, 200) AS band_from
    FROM orders
) o
GROUP BY band_from
ORDER BY band_from;
