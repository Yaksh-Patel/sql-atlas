-- Tests for the third quarter without the year, so July to September of 2023 and 2024 count too.
WITH contacts AS (
    SELECT customer_id, sent_at::date AS contact_on, sent_at AS at, 'email' AS channel, template AS kind
    FROM customer_emails
    WHERE NOT bounced AND EXTRACT(QUARTER FROM sent_at) = 3
    UNION ALL
    SELECT recipient_id, posted_on, posted_on::timestamp, 'post', letter_type
    FROM letters
    WHERE EXTRACT(QUARTER FROM posted_on) = 3
)
SELECT customer_id,
       COUNT(*) AS contacts,
       MAX(contact_on) AS last_contact_on
FROM contacts
GROUP BY customer_id;
