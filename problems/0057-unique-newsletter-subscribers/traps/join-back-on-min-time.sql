-- Finds each subscriber's MIN(signed_up_at) and joins back on it: two signups at that same moment both match, so the subscriber counts under both sources.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at,
           regexp_replace(lower(btrim(email)), '\+[^@]*@', '@') AS subscriber
    FROM newsletter_signups
    WHERE btrim(email) <> ''
),
first_time AS (
    SELECT subscriber, MIN(signed_up_at) AS first_at
    FROM cleaned
    GROUP BY subscriber
)
SELECT c.source, COUNT(DISTINCT c.subscriber) AS subscribers
FROM cleaned c
JOIN first_time f ON f.subscriber = c.subscriber AND f.first_at = c.signed_up_at
GROUP BY c.source;
