-- Filters emails with sent_at BETWEEN '2025-07-01' AND '2025-09-30', which stops at midnight at the start of 30 September and loses that day's emails.
WITH contacts AS (
    SELECT customer_id, sent_at::date AS contact_on
    FROM customer_emails
    WHERE NOT bounced
      AND sent_at BETWEEN '2025-07-01' AND '2025-09-30'
    UNION ALL
    SELECT recipient_id, posted_on
    FROM letters
    WHERE posted_on BETWEEN '2025-07-01' AND '2025-09-30'
)
SELECT customer_id, COUNT(*) AS contacts, MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
