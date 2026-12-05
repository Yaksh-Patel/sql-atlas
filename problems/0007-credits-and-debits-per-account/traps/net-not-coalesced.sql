-- COALESCE on the two totals but not inside the net: credits-only or debits-only accounts get a NULL net.
SELECT account_id,
       COALESCE(SUM(CASE WHEN direction = 'credit' THEN amount END), 0) AS total_credits,
       COALESCE(SUM(CASE WHEN direction = 'debit'  THEN amount END), 0) AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount END)
         - SUM(CASE WHEN direction = 'debit' THEN amount END) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
