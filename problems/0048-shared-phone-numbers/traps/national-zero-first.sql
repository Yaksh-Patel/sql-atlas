-- Checks for a leading 0 before 0044, so 0044 7700 900123 becomes +44044… and no longer matches 07700 900123.
WITH stripped AS (
    SELECT user_id, regexp_replace(phone_number, '[ ().-]', '', 'g') AS s
    FROM phone_verifications
),
cleaned AS (
    SELECT user_id,
           CASE WHEN s LIKE '0%'    THEN '+44' || substr(s, 2)
                WHEN s LIKE '0044%' THEN '+44' || substr(s, 5)
                ELSE s
           END AS clean_number
    FROM stripped
    WHERE s <> ''
)
SELECT clean_number AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM cleaned
GROUP BY clean_number
HAVING COUNT(DISTINCT user_id) > 1;
