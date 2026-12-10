-- Rules out a ban with one NOT EXISTS over both users of the message, and finds replies with IN against the list of answered messages.
SELECT m.sent_at::date AS sent_on,
       COUNT(*) AS messages,
       ROUND(100.0 * COUNT(*) FILTER (
                 WHERE m.message_id IN (SELECT reply_to_message_id FROM direct_messages))
             / COUNT(*), 1) AS reply_rate_pct
FROM direct_messages m
WHERE m.sent_at >= '2025-05-05'
  AND m.sent_at <  '2025-05-12'
  AND NOT EXISTS (SELECT 1
                  FROM users u
                  WHERE u.user_id IN (m.sender_id, m.recipient_id)
                    AND u.banned_at <= m.sent_at)
GROUP BY m.sent_at::date
ORDER BY sent_on;
