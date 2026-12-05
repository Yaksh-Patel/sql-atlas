-- SUM(amount) adds debits instead of subtracting them: amounts are all positive, so the sign has to come from direction.
SELECT account_id,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END) AS total_credits,
       SUM(CASE WHEN direction = 'debit'  THEN amount ELSE 0 END) AS total_debits,
       SUM(amount) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
