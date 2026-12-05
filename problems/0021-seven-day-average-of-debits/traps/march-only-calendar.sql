-- Builds the calendar for March only, so the first six days of March average over fewer than seven days and February is ignored.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-03-01', date '2025-03-31', interval '1 day') AS d
),
daily AS (
    SELECT c.day, COALESCE(SUM(t.amount), 0) AS debit_total
    FROM calendar AS c
    LEFT JOIN transactions AS t
           ON t.direction = 'debit' AND t.posted_at >= c.day AND t.posted_at < c.day + 1
    GROUP BY c.day
)
SELECT day, ROUND(debit_total, 2) AS debit_total,
       ROUND(AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS avg_7_day
FROM daily
ORDER BY day;
