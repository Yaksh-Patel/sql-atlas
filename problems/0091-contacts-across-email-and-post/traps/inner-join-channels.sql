-- Joins emails to letters on the customer and counts distinct ids from each side, so a customer reached by only one channel has no row.
WITH e AS (
    SELECT * FROM customer_emails
    WHERE NOT bounced
      AND sent_at >= '2025-07-01'
      AND sent_at <  '2025-10-01'
),
l AS (
    SELECT * FROM letters
    WHERE posted_on >= '2025-07-01'
      AND posted_on <  '2025-10-01'
)
SELECT e.customer_id,
       COUNT(DISTINCT e.email_id) + COUNT(DISTINCT l.letter_id) AS contacts,
       GREATEST(MAX(e.sent_at)::date, MAX(l.posted_on))         AS last_contact_on
FROM e
JOIN l ON l.recipient_id = e.customer_id
GROUP BY e.customer_id;
