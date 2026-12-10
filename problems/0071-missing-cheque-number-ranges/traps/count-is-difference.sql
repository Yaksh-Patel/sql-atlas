-- Counts the missing numbers as next - current, one too many: between 104 and 107 only 105 and 106 are missing.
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
       cheque_number + 1           AS first_missing,
       next_number - 1             AS last_missing,
       next_number - cheque_number AS missing_count
FROM with_next
WHERE next_number > cheque_number + 1
ORDER BY account_id, first_missing;
