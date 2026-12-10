-- LEAD without PARTITION BY runs through every account's numbers as one list, so the space between two accounts' chequebooks looks like a gap, and one account's numbers can hide another's.
WITH numbers AS (
    SELECT DISTINCT account_id, cheque_number
    FROM cheques
    WHERE cheque_number IS NOT NULL
),
with_next AS (
    SELECT account_id, cheque_number,
           LEAD(cheque_number) OVER (ORDER BY cheque_number, account_id) AS next_number
    FROM numbers
)
SELECT account_id,
       cheque_number + 1               AS first_missing,
       next_number - 1                 AS last_missing,
       next_number - cheque_number - 1 AS missing_count
FROM with_next
WHERE next_number > cheque_number + 1
ORDER BY account_id, first_missing;
