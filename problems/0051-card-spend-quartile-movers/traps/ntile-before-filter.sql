-- Splits each half into quartiles over everyone who spent in it, and only then drops the customers missing from the other half: the quartile sizes are wrong.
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
quartiles AS (
    SELECT customer_id, half,
           NTILE(4) OVER (PARTITION BY half ORDER BY spend DESC, customer_id) AS quartile
    FROM half_spend
)
SELECT h1.customer_id,
       h1.quartile AS h1_quartile,
       h2.quartile AS h2_quartile,
       h1.quartile - h2.quartile AS places_moved
FROM quartiles AS h1
JOIN quartiles AS h2 ON h2.customer_id = h1.customer_id AND h2.half = 2
WHERE h1.half = 1
  AND h1.quartile <> h2.quartile;
