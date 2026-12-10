-- Groups 2024 and 2025 purchases by month number and sums each year with FILTER, side by side; NULLIF turns an empty 2024 month into a NULL growth.
WITH by_month AS (
    SELECT EXTRACT(MONTH FROM posted_at)::int AS m,
           COALESCE(SUM(amount) FILTER (WHERE posted_at >= '2025-01-01'), 0) AS spend,
           COALESCE(SUM(amount) FILTER (WHERE posted_at <  '2025-01-01'), 0) AS spend_year_before
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
      AND posted_at >= '2024-01-01'
      AND posted_at <  '2026-01-01'
    GROUP BY 1
)
SELECT make_date(2025, m, 1) AS month,
       spend,
       spend_year_before,
       ROUND(100 * (spend - spend_year_before) / NULLIF(spend_year_before, 0), 1) AS growth_pct
FROM by_month
WHERE spend > 0
ORDER BY month;
