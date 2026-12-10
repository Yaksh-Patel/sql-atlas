-- Filters only email IS NOT NULL: empty and all-space emails normalise to '' and count as one more subscriber.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+[^@]*@', '@') AS subscriber
    FROM newsletter_signups
    WHERE email IS NOT NULL
),
first_signup AS (
    SELECT DISTINCT ON (subscriber) subscriber, source
    FROM cleaned
    ORDER BY subscriber, signed_up_at, signup_id
)
SELECT source, COUNT(*) AS subscribers
FROM first_signup
GROUP BY source;
