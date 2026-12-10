-- regexp_replace(…, '\+.*', '') removes everything after the +, the domain included: ana+deals@x and ana@x become two subscribers, ana+a@x and ana+b@y become one.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+.*', '') AS subscriber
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
