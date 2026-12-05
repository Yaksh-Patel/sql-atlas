-- The March filter is in WHERE, not ON: it throws away the NULL rows the LEFT JOIN kept, so no account can ever be returned.
SELECT a.account_id, a.account_type
FROM accounts AS a
LEFT JOIN transactions AS t ON t.account_id = a.account_id
WHERE t.posted_at >= '2025-03-01'
  AND t.posted_at <  '2025-04-01'
  AND t.txn_id IS NULL;
