-- Partitions by month number and takes LAG(spend), the previous year that had purchases in that month: when last year had none it reaches back to the year before.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
),
compared AS (
    SELECT month, spend,
           LAG(spend) OVER (PARTITION BY EXTRACT(MONTH FROM month) ORDER BY month) AS prev_spend
    FROM monthly
)
SELECT month,
       spend,
       COALESCE(prev_spend, 0) AS spend_year_before,
       ROUND(100 * (spend - prev_spend) / prev_spend, 1) AS growth_pct
FROM compared
WHERE month >= '2025-01-01'
  AND month <  '2026-01-01'
ORDER BY month;
