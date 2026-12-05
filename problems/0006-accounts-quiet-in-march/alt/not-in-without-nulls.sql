-- NOT IN is safe once the subquery can't return NULL: unmatched transactions are filtered out first.
SELECT account_id, account_type
FROM accounts
WHERE account_id NOT IN (
    SELECT account_id
    FROM transactions
    WHERE account_id IS NOT NULL
      AND posted_at >= '2025-03-01'
      AND posted_at <  '2025-04-01'
);
