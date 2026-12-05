-- Forgets the period: finds accounts with no transactions ever, missing those that were only active outside March.
SELECT a.account_id, a.account_type
FROM accounts AS a
LEFT JOIN transactions AS t ON t.account_id = a.account_id
WHERE t.txn_id IS NULL;
