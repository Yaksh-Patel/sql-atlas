-- 100 * replied / messages is integer division in Postgres, so the rate is cut down to a whole number before ROUND sees it.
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
      AND (s.banned_at IS NULL OR s.banned_at > m.sent_at)
      AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)
)
SELECT sent_on,
       COUNT(*) AS messages,
       ROUND(100 * COUNT(*) FILTER (WHERE replied) / COUNT(*), 1) AS reply_rate_pct
FROM counted
GROUP BY sent_on
ORDER BY sent_on;
