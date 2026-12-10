-- Divides the change by this year's spend instead of last year's, so growth is measured against the wrong base.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
)
SELECT cur.month,
       cur.spend,
       COALESCE(prev.spend, 0) AS spend_year_before,
       ROUND(100 * (cur.spend - prev.spend) / cur.spend, 1) AS growth_pct
FROM monthly cur
LEFT JOIN monthly prev
       ON prev.month = (cur.month - interval '1 year')::date
WHERE cur.month >= '2025-01-01'
  AND cur.month <  '2026-01-01'
ORDER BY cur.month;
