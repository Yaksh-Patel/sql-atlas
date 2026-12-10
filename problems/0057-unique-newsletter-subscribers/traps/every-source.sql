-- COUNT(DISTINCT subscriber) per source: a subscriber who signed up through three forms counts under all three, not only the first.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+[^@]*@', '@') AS subscriber
    FROM newsletter_signups
    WHERE btrim(email) <> ''
)
SELECT source, COUNT(DISTINCT subscriber) AS subscribers
FROM cleaned
GROUP BY source;
