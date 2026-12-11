-- The week is picked as ISO week 19 without the year, so week 19 of 2024 counts.
WITH counted AS (
    SELECT m.sent_at::date AS sent_on,
           EXISTS (SELECT 1 FROM direct_messages rep WHERE rep.reply_to_message_id = m.message_id ) AS replied
    FROM direct_messages m
    JOIN users s ON s.user_id = m.sender_id
    JOIN users r ON r.user_id = m.recipient_id
    WHERE EXTRACT(WEEK FROM m.sent_at) = 19 AND (s.banned_at IS NULL OR s.banned_at > m.sent_at) AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)
)
SELECT sent_on, COUNT(*) AS messages, ROUND(100.0 * COUNT(*) FILTER (WHERE replied) / COUNT(*), 1) AS reply_rate_pct
FROM counted GROUP BY sent_on ORDER BY sent_on;
