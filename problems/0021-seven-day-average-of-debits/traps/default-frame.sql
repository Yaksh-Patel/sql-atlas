-- Leaves out the frame clause. With ORDER BY the default frame is RANGE UNBOUNDED PRECEDING, so this is a running average since 23 February, not a seven-day one.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-02-23', date '2025-03-31', interval '1 day') AS d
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
           ROUND(AVG(debit_total) OVER (ORDER BY day), 2) AS avg_7_day
    FROM daily
) AS w
WHERE day >= date '2025-03-01'
ORDER BY day;
