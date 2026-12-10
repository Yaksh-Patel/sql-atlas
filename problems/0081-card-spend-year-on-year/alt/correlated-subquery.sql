-- Totals each 2025 month, then looks up the same month of 2024 with a scalar subquery over the half-open range a year earlier.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
      AND posted_at >= '2025-01-01'
      AND posted_at <  '2026-01-01'
    GROUP BY 1
),
compared AS (
    SELECT month, spend,
           (SELECT COALESCE(SUM(t.amount), 0)
            FROM transactions t
            WHERE t.direction = 'debit'
              AND t.merchant_category IS NOT NULL
              AND t.posted_at >= m.month - interval '1 year'
              AND t.posted_at <  m.month - interval '1 year' + interval '1 month') AS spend_year_before
    FROM monthly m
)
SELECT month, spend, spend_year_before,
       ROUND(100 * (spend - spend_year_before) / NULLIF(spend_year_before, 0), 1) AS growth_pct
FROM compared
ORDER BY month;
