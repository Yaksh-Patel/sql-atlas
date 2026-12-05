-- A RANGE frame of INTERVAL '6 days' is also right, as long as the calendar has a row for every day.
WITH daily AS (
    SELECT c.d::date AS day,
           (SELECT COALESCE(SUM(t.amount), 0)
            FROM transactions AS t
            WHERE t.direction = 'debit' AND t.posted_at::date = c.d::date) AS debit_total
    FROM generate_series(timestamp '2025-02-23', timestamp '2025-03-31', interval '1 day') AS c(d)
)
SELECT day, debit_total, avg_7_day
FROM (
    SELECT day,
           ROUND(debit_total, 2) AS debit_total,
           ROUND(SUM(debit_total) OVER (ORDER BY day RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW) / 7, 2) AS avg_7_day
    FROM daily
) AS w
WHERE day >= date '2025-03-01'
ORDER BY day;
