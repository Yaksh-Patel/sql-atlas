-- No regular expressions: split_part cuts the address at the @ and the local part at the first +, and ROW_NUMBER picks each subscriber's first signup.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at, lower(trim(email)) AS e
    FROM newsletter_signups
    WHERE trim(email) <> ''
),
ranked AS (
    SELECT source,
           ROW_NUMBER() OVER (
               PARTITION BY split_part(split_part(e, '@', 1), '+', 1) || '@' || split_part(e, '@', 2)
               ORDER BY signed_up_at, signup_id
           ) AS rn
    FROM cleaned
)
SELECT source, COUNT(*) AS subscribers
FROM ranked
WHERE rn = 1
GROUP BY source;
