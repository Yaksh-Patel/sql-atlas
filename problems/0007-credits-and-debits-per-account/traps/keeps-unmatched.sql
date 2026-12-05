-- No account_id IS NOT NULL filter: the unmatched payments show up as an extra row with a NULL account.
SELECT account_id,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END)       AS total_credits,
       SUM(CASE WHEN direction = 'debit'  THEN amount ELSE 0 END)       AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) AS net_flow
FROM transactions
GROUP BY account_id;
