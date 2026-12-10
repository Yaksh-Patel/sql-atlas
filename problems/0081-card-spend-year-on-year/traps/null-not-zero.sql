-- Uses a LEFT JOIN but leaves last year's spend as NULL when there were no purchases, where the statement asks for 0.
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
LEFT JOIN monthly prev
       ON prev.month = (cur.month - interval '1 year')::date
WHERE cur.month >= '2025-01-01'
  AND cur.month <  '2026-01-01'
ORDER BY cur.month;
