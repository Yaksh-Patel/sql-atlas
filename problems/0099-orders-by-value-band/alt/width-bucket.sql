-- Numbers the bands 1 to 9 with width_bucket, which puts a value on an edge in the bucket above and anything from 200 up in bucket 9, then joins the orders onto generate_series(1, 9).
SELECT CASE WHEN n = 9 THEN '200+'
            ELSE (n - 1) * 25 || '-' || n * 25
       END AS band,
       COUNT(o.order_id) AS orders
FROM generate_series(1, 9) AS n
LEFT JOIN orders o ON width_bucket(o.amount, 0, 200, 8) = n
GROUP BY n
ORDER BY n;
