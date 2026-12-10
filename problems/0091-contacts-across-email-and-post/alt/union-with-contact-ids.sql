-- Uses plain UNION, which is safe here because every row carries its channel and its own email or letter id, so no two contacts are ever identical.
WITH contacts AS (
    SELECT 'email' AS channel, email_id AS contact_id, customer_id, sent_at::date AS contact_on
    FROM customer_emails
    WHERE NOT bounced
      AND sent_at >= '2025-07-01'
      AND sent_at <  '2025-10-01'
    UNION
    SELECT 'post', letter_id, recipient_id, posted_on
    FROM letters
    WHERE posted_on BETWEEN '2025-07-01' AND '2025-09-30'
)
SELECT customer_id, COUNT(*) AS contacts, MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
