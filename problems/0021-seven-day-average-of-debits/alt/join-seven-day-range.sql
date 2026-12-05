-- No window function: join each March day to the debits of its own seven-day range, then divide the two sums.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-03-01', date '2025-03-31', interval '1 day') AS d
)
SELECT c.day,
       ROUND(COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at >= c.day), 0), 2) AS debit_total,
       ROUND(COALESCE(SUM(t.amount), 0) / 7, 2) AS avg_7_day
FROM calendar AS c
LEFT JOIN transactions AS t
       ON t.direction = 'debit'
      AND t.posted_at >= c.day - 6
      AND t.posted_at < c.day + 1
GROUP BY c.day
ORDER BY c.day;
