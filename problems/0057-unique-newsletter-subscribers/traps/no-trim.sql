-- Lower-cases and drops the +tag but keeps padding spaces in the key, so ' tom@…' and 'tom@…' count as two subscribers.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(email), '\+[^@]*@', '@') AS subscriber
    FROM newsletter_signups
    WHERE btrim(email) <> ''
),
first_signup AS (
    SELECT DISTINCT ON (subscriber) subscriber, source
    FROM cleaned
    ORDER BY subscriber, signed_up_at, signup_id
)
SELECT source, COUNT(*) AS subscribers
FROM first_signup
GROUP BY source;
