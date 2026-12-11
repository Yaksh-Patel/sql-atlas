-- The tag is matched as \+[a-z0-9+]*@, a list of what a tag may hold: a tag with a dot, hyphen or underscore is not removed, so that address counts as a new subscriber.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+[a-z0-9+]*@', '@') AS subscriber
    FROM newsletter_signups WHERE btrim(email) <> ''),
first_signup AS (
    SELECT DISTINCT ON (subscriber) subscriber, source FROM cleaned ORDER BY subscriber, signed_up_at, signup_id)
SELECT source, COUNT(*) AS subscribers FROM first_signup GROUP BY source;
