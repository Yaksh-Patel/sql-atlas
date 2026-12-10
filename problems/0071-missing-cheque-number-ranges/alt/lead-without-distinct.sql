-- Skips the DISTINCT: a repeated number's LEAD is the same number, a difference of 0, which the "> + 1" test already filters out.
SELECT account_id,
       cheque_number + 1               AS first_missing,
       next_number - 1                 AS last_missing,
       next_number - cheque_number - 1 AS missing_count
FROM (
    SELECT account_id,
           cheque_number,
           LEAD(cheque_number) OVER (PARTITION BY account_id ORDER BY cheque_number) AS next_number
    FROM cheques
    WHERE cheque_number IS NOT NULL
) s
WHERE next_number - cheque_number > 1
ORDER BY account_id, first_missing;
