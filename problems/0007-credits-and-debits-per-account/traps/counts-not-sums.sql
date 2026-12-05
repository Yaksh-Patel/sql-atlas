-- COUNT(CASE …) counts the transactions in each direction instead of adding up their amounts.
SELECT account_id,
       COUNT(CASE WHEN direction = 'credit' THEN amount END) AS total_credits,
       COUNT(CASE WHEN direction = 'debit'  THEN amount END) AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
