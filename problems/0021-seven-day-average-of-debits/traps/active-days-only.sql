-- Groups the debits by day without a calendar, so quiet days have no row: they are missing from the output and the "six rows before" reach back past them.
WITH daily AS (
    SELECT posted_at::date AS day, SUM(amount) AS debit_total
    FROM transactions
    WHERE direction = 'debit'
      AND posted_at >= '2025-02-23' AND posted_at < '2025-04-01'
    GROUP BY posted_at::date
)
SELECT day, debit_total, avg_7_day
FROM (
    SELECT day, ROUND(debit_total, 2) AS debit_total,
           ROUND(AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS avg_7_day
    FROM daily
) AS w
WHERE day >= date '2025-03-01'
ORDER BY day;
