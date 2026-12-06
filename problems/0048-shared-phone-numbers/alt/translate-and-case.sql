-- translate() deletes the separators (characters with no partner in the target list), then a CASE checks the longer prefixes first.
WITH stripped AS (
    SELECT user_id, translate(phone_number, ' ().-', '') AS s
    FROM phone_verifications
),
cleaned AS (
    SELECT user_id,
           CASE WHEN s LIKE '+44%'  THEN '+44' || substr(s, 4)
                WHEN s LIKE '0044%' THEN '+44' || substr(s, 5)
                ELSE '+44' || substr(s, 2)
           END AS clean_number
    FROM stripped
    WHERE s <> ''
)
SELECT clean_number AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM cleaned
GROUP BY clean_number
HAVING COUNT(DISTINCT user_id) > 1;
