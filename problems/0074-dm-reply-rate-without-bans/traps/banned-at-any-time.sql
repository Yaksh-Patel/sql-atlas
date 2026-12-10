-- Excludes anyone who has ever been banned, even for messages sent long before the ban.
WITH counted AS (
    SELECT m.sent_at::date AS sent_on,
           EXISTS (SELECT 1
                   FROM direct_messages rep
                   WHERE rep.reply_to_message_id = m.message_id) AS replied
    FROM direct_messages m
    JOIN users s ON s.user_id = m.sender_id
    JOIN users r ON r.user_id = m.recipient_id
    WHERE m.sent_at >= '2025-05-05'
      AND m.sent_at <  '2025-05-12'
      AND s.banned_at IS NULL
      AND r.banned_at IS NULL
)
SELECT sent_on,
       COUNT(*) AS messages,
       ROUND(100.0 * COUNT(*) FILTER (WHERE replied) / COUNT(*), 1) AS reply_rate_pct
FROM counted
GROUP BY sent_on
ORDER BY sent_on;
