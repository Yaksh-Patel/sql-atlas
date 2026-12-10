-- Stacks sent_at (a timestamp) on top of posted_on (a date) without a cast; Postgres turns the column into timestamps, so the last contact prints with 00:00:00 or a time of day instead of as a date.
WITH contacts AS (
    SELECT customer_id, sent_at AS contact_at
    FROM customer_emails
    WHERE NOT bounced
      AND sent_at >= '2025-07-01'
      AND sent_at <  '2025-10-01'
    UNION ALL
    SELECT recipient_id, posted_on
    FROM letters
    WHERE posted_on >= '2025-07-01'
      AND posted_on <  '2025-10-01'
)
SELECT customer_id, COUNT(*) AS contacts, MAX(contact_at) AS last_contact_on
FROM contacts
GROUP BY customer_id;
