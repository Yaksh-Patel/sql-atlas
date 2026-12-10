-- position() finds the + and the @; a signup is first when NOT EXISTS an earlier signup by the same subscriber, compared as (signed_up_at, signup_id) pairs.
WITH cleaned AS (
    SELECT signup_id, source, signed_up_at, e,
           CASE WHEN position('+' IN e) > 0
                THEN left(e, position('+' IN e) - 1) || substring(e FROM position('@' IN e))
                ELSE e
           END AS subscriber
    FROM (
        SELECT signup_id, source, signed_up_at, lower(btrim(email)) AS e
        FROM newsletter_signups
    ) t
    WHERE e <> ''
)
SELECT c.source, COUNT(*) AS subscribers
FROM cleaned c
WHERE NOT EXISTS (
    SELECT 1
    FROM cleaned earlier
    WHERE earlier.subscriber = c.subscriber
      AND (earlier.signed_up_at, earlier.signup_id) < (c.signed_up_at, c.signup_id)
)
GROUP BY c.source;
