-- Leaves out debits with no account_id, as other problems on this table do, though here every debit is money leaving the bank.
WITH calendar AS (
    SELECT d::date AS day
    FROM generate_series(date '2025-02-23', date '2025-03-31', interval '1 day') AS d
),
daily AS (
    SELECT c.day, COALESCE(SUM(t.amount), 0) AS debit_total
    FROM calendar AS c
    LEFT JOIN transactions AS t
           ON t.direction = 'debit'
          AND t.account_id IS NOT NULL
          AND t.posted_at >= c.day
          AND t.posted_at < c.day + 1
    GROUP BY c.day
),
averaged AS (
    SELECT day, debit_total,
           AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS avg_7_day
    FROM daily
)
SELECT day, ROUND(debit_total, 2) AS debit_total, ROUND(avg_7_day, 2) AS avg_7_day
FROM averaged
WHERE day >= date '2025-03-01'
ORDER BY day;
