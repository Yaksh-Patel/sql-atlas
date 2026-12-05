-- BETWEEN '2025-03-01' AND '2025-04-01' includes both ends, so a transaction at exactly midnight on 1 April counts as March.
SELECT a.account_id, a.account_type
FROM accounts AS a
WHERE NOT EXISTS (
    SELECT 1 FROM transactions AS t
    WHERE t.account_id = a.account_id
      AND t.posted_at BETWEEN '2025-03-01' AND '2025-04-01'
);
