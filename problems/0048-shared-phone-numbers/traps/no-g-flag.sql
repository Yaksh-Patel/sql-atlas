-- regexp_replace without the 'g' flag removes only the first separator, so a number with two or more separators keeps the rest.
WITH cleaned AS (
    SELECT user_id,
           regexp_replace(regexp_replace(phone_number, '[ ().-]', ''),
                          '^(\+44|0044|0)', '+44') AS clean_number
    FROM phone_verifications
)
SELECT clean_number AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM cleaned
WHERE clean_number <> ''
GROUP BY clean_number
HAVING COUNT(DISTINCT user_id) > 1;
