-- Joins to last year's month with an inner join, so a 2025 month with no purchases a year earlier disappears.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
)
SELECT cur.month,
       cur.spend,
       prev.spend AS spend_year_before,
       ROUND(100 * (cur.spend - prev.spend) / prev.spend, 1) AS growth_pct
FROM monthly cur
JOIN monthly prev
  ON prev.month = (cur.month - interval '1 year')::date
WHERE cur.month >= '2025-01-01'
  AND cur.month <  '2026-01-01'
ORDER BY cur.month;
