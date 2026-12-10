-- Reports the two cheques either side of the gap (which were presented) as its start and end, instead of the first and last missing number.
WITH numbers AS (
    SELECT DISTINCT account_id, cheque_number
    FROM cheques
    WHERE cheque_number IS NOT NULL
),
with_next AS (
    SELECT account_id, cheque_number,
           LEAD(cheque_number) OVER (PARTITION BY account_id ORDER BY cheque_number) AS next_number
    FROM numbers
)
SELECT account_id,
       cheque_number                   AS first_missing,
       next_number                     AS last_missing,
       next_number - cheque_number - 1 AS missing_count
FROM with_next
WHERE next_number > cheque_number + 1
ORDER BY account_id, first_missing;
