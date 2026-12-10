-- Joins users once for both roles: each message gets a row per user, the ban check runs on each row separately, so a message with one banned side survives through the other side's row.
SELECT m.sent_at::date AS sent_on,
       COUNT(DISTINCT m.message_id) AS messages,
       ROUND(100.0 * COUNT(DISTINCT m.message_id) FILTER (
                 WHERE EXISTS (SELECT 1 FROM direct_messages rep
                               WHERE rep.reply_to_message_id = m.message_id))
             / COUNT(DISTINCT m.message_id), 1) AS reply_rate_pct
FROM direct_messages m
JOIN users u ON u.user_id IN (m.sender_id, m.recipient_id)
WHERE m.sent_at >= '2025-05-05'
  AND m.sent_at <  '2025-05-12'
  AND (u.banned_at IS NULL OR u.banned_at > m.sent_at)
GROUP BY m.sent_at::date
ORDER BY sent_on;
