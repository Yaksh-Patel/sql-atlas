-- ROWS BETWEEN 7 PRECEDING AND CURRENT ROW is eight rows: the day itself plus seven before it.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-02-22', date '2025-03-31', interval '1 day') AS d
),
daily AS (
    SELECT c.day, COALESCE(SUM(t.amount), 0) AS debit_total
    FROM calendar AS c
    LEFT JOIN transactions AS t
           ON t.direction = 'debit' AND t.posted_at >= c.day AND t.posted_at < c.day + 1
    GROUP BY c.day
)
SELECT day, debit_total, avg_7_day
FROM (
    SELECT day, ROUND(debit_total, 2) AS debit_total,
           ROUND(AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 7 PRECEDING AND CURRENT ROW), 2) AS avg_7_day
    FROM daily
) AS w
WHERE day >= date '2025-03-01'
ORDER BY day;
