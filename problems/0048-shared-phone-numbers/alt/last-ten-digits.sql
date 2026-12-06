-- Keep only the digits and take the last ten: every number is a prefix plus 10 digits, so the prefix falls away and +44 goes back on.
WITH digits AS (
    SELECT user_id, regexp_replace(phone_number, '[^0-9]', '', 'g') AS digits
    FROM phone_verifications
)
SELECT '+44' || right(digits, 10) AS phone_number,
       COUNT(DISTINCT user_id) AS accounts
FROM digits
WHERE digits <> ''
GROUP BY right(digits, 10)
HAVING COUNT(DISTINCT user_id) > 1;
