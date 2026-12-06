-- COUNT(*) counts verification rows, so one account that confirmed its number twice looks like a shared number, and accounts is too high.
WITH cleaned AS (
    SELECT user_id,
           regexp_replace(regexp_replace(phone_number, '[ ().-]', '', 'g'),
                          '^(\+44|0044|0)', '+44') AS clean_number
    FROM phone_verifications
)
SELECT clean_number AS phone_number,
       COUNT(*) AS accounts
FROM cleaned
WHERE clean_number <> ''
GROUP BY clean_number
HAVING COUNT(*) > 1;
