-- Strips spaces and hyphens but forgets full stops and brackets, so (020) 7946 0815 and 020.7946.0815 stay different numbers.
WITH cleaned AS (
    SELECT user_id,
           regexp_replace(regexp_replace(phone_number, '[ -]', '', 'g'),
                          '^(\+44|0044|0)', '+44') AS clean_number
    FROM phone_verifications
)
SELECT clean_number AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM cleaned
WHERE clean_number <> ''
GROUP BY clean_number
HAVING COUNT(DISTINCT user_id) > 1;
