-- Drops NULL numbers but not empty or all-space ones: those clean to '' and turn up as a "shared" blank number.
WITH cleaned AS (
    SELECT user_id,
           regexp_replace(regexp_replace(phone_number, '[ ().-]', '', 'g'),
                          '^(\+44|0044|0)', '+44') AS clean_number
    FROM phone_verifications
    WHERE phone_number IS NOT NULL
)
SELECT clean_number AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM cleaned
GROUP BY clean_number
HAVING COUNT(DISTINCT user_id) > 1;
