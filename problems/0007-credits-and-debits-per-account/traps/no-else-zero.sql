-- CASE without ELSE gives NULL for the other direction, and SUM over only NULLs is NULL, not 0; the net is then NULL too.
SELECT account_id,
       SUM(CASE WHEN direction = 'credit' THEN amount END) AS total_credits,
       SUM(CASE WHEN direction = 'debit'  THEN amount END) AS total_debits,
       SUM(CASE WHEN direction = 'credit' THEN amount END)
         - SUM(CASE WHEN direction = 'debit' THEN amount END) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
