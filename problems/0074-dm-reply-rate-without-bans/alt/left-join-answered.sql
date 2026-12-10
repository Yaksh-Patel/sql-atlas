-- LEFT JOINs a de-duplicated list of answered message ids, so a message with several replies still joins once, and averages a 0/1 flag.
WITH answered AS (
    SELECT DISTINCT reply_to_message_id AS message_id
    FROM direct_messages
    WHERE reply_to_message_id IS NOT NULL
)
SELECT m.sent_at::date AS sent_on,
       COUNT(*) AS messages,
       ROUND(100 * AVG(CASE WHEN a.message_id IS NOT NULL THEN 1 ELSE 0 END), 1) AS reply_rate_pct
FROM direct_messages m
JOIN users s ON s.user_id = m.sender_id
JOIN users r ON r.user_id = m.recipient_id
LEFT JOIN answered a ON a.message_id = m.message_id
WHERE m.sent_at >= '2025-05-05'
  AND m.sent_at <  '2025-05-12'
  AND COALESCE(s.banned_at > m.sent_at, true)
  AND COALESCE(r.banned_at > m.sent_at, true)
GROUP BY m.sent_at::date
ORDER BY sent_on;
