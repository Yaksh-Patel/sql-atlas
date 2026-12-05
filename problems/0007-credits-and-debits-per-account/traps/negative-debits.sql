-- Signs the debits in their own column: the net is right, but total_debits should be a positive amount.
SELECT account_id,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END)  AS total_credits,
       SUM(CASE WHEN direction = 'debit'  THEN -amount ELSE 0 END) AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
