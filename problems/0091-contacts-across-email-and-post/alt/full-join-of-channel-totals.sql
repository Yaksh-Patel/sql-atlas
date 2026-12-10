-- Counts each channel separately, then FULL JOINs the two summaries so customers reached by only one channel are kept; GREATEST skips the NULL side.
WITH by_email AS (
    SELECT customer_id, COUNT(*) AS n, MAX(sent_at)::date AS last_on
    FROM customer_emails
    WHERE NOT bounced
      AND sent_at >= '2025-07-01'
      AND sent_at <  '2025-10-01'
    GROUP BY customer_id
),
by_post AS (
    SELECT recipient_id AS customer_id, COUNT(*) AS n, MAX(posted_on) AS last_on
    FROM letters
    WHERE posted_on >= '2025-07-01'
      AND posted_on <  '2025-10-01'
    GROUP BY recipient_id
)
SELECT COALESCE(e.customer_id, p.customer_id) AS customer_id,
       COALESCE(e.n, 0) + COALESCE(p.n, 0)    AS contacts,
       GREATEST(e.last_on, p.last_on)         AS last_contact_on
FROM by_email e
FULL JOIN by_post p ON p.customer_id = e.customer_id;
