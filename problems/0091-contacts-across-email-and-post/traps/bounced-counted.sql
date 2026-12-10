-- Forgets to leave out bounced emails, which never reached the customer.
WITH contacts AS (
    SELECT customer_id, sent_at::date AS contact_on
    FROM customer_emails
    WHERE sent_at >= '2025-07-01'
      AND sent_at <  '2025-10-01'
    UNION ALL
    SELECT recipient_id, posted_on
    FROM letters
    WHERE posted_on >= '2025-07-01'
      AND posted_on <  '2025-10-01'
)
SELECT customer_id, COUNT(*) AS contacts, MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
