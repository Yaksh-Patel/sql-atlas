WITH bands AS (
    -- The nine band starts, whether or not any order falls in them.
    SELECT generate_series(0, 200, 25) AS band_from
),
order_bands AS (
    -- Round each amount down to its band start; everything from 200 up shares the top band.
    SELECT order_id,
           LEAST(floor(amount / 25) * 25, 200) AS band_from
    FROM orders
)
SELECT CASE WHEN b.band_from = 200 THEN '200+'
            ELSE b.band_from || '-' || (b.band_from + 25)
       END AS band,
       COUNT(o.order_id) AS orders
FROM bands b
LEFT JOIN order_bands o ON o.band_from = b.band_from
GROUP BY b.band_from
ORDER BY b.band_from;
