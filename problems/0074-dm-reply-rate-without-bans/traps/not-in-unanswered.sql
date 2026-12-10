-- Counts unanswered messages with NOT IN over reply_to_message_id; that column is NULL for every message that isn't a reply, so NOT IN is never true and every day shows 100.
WITH counted AS (
    SELECT m.sent_at::date AS sent_on,
           m.message_id NOT IN (SELECT reply_to_message_id FROM direct_messages) AS unanswered
    FROM direct_messages m
    JOIN users s ON s.user_id = m.sender_id
    JOIN users r ON r.user_id = m.recipient_id
    WHERE m.sent_at >= '2025-05-05'
      AND m.sent_at <  '2025-05-12'
      AND (s.banned_at IS NULL OR s.banned_at > m.sent_at)
      AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)
)
SELECT sent_on,
       COUNT(*) AS messages,
       ROUND(100 - 100.0 * COUNT(*) FILTER (WHERE unanswered) / COUNT(*), 1) AS reply_rate_pct
FROM counted
GROUP BY sent_on
ORDER BY sent_on;
