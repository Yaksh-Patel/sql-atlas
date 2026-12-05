-- Gets the seven dates right with a RANGE frame, but over the days that had debits only, so AVG divides by the number of busy days instead of 7.
WITH daily AS (
    SELECT posted_at::date AS day, SUM(amount) AS debit_total
    FROM transactions
    WHERE direction = 'debit'
      AND posted_at >= '2025-02-23' AND posted_at < '2025-04-01'
    GROUP BY posted_at::date
),
averaged AS (
    SELECT day, debit_total,
           AVG(debit_total) OVER (ORDER BY day RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW) AS avg_7_day
    FROM daily
)
SELECT c.d::date AS day,
       ROUND(COALESCE(a.debit_total, 0), 2) AS debit_total,
       ROUND(COALESCE(a.avg_7_day, 0), 2) AS avg_7_day
FROM generate_series(date '2025-03-01', date '2025-03-31', interval '1 day') AS c(d)
LEFT JOIN averaged AS a ON a.day = c.d::date
ORDER BY 1;
