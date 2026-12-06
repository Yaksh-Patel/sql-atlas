-- One row per customer and half, kept only for customers with spend in both halves; NTILE runs once with PARTITION BY half, then a self-join puts the two quartiles side by side.
WITH half_spend AS (
    SELECT a.customer_id,
           CASE WHEN t.posted_at < timestamp '2025-07-01' THEN 1 ELSE 2 END AS half,
           SUM(t.amount) AS spend
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    WHERE a.account_type = 'credit_card'
      AND t.direction = 'debit'
      AND t.posted_at >= timestamp '2025-01-01'
      AND t.posted_at <  timestamp '2026-01-01'
    GROUP BY a.customer_id, 2
),
both_halves AS (
    SELECT customer_id, half, spend
    FROM half_spend
    WHERE customer_id IN (SELECT customer_id FROM half_spend GROUP BY customer_id HAVING COUNT(*) = 2)
),
quartiles AS (
    SELECT customer_id, half,
           NTILE(4) OVER (PARTITION BY half ORDER BY spend DESC, customer_id) AS quartile
    FROM both_halves
)
SELECT h1.customer_id,
       h1.quartile AS h1_quartile,
       h2.quartile AS h2_quartile,
       h1.quartile - h2.quartile AS places_moved
FROM quartiles AS h1
JOIN quartiles AS h2 ON h2.customer_id = h1.customer_id AND h2.half = 2
WHERE h1.half = 1
  AND h1.quartile <> h2.quartile;
