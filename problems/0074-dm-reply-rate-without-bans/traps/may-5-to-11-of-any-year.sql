-- The week is picked as 5 to 11 May without the year, so the same dates in 2024 count.
WITH counted AS (
    SELECT m.sent_at::date AS sent_on,
           EXISTS (SELECT 1 FROM direct_messages rep WHERE rep.reply_to_message_id = m.message_id ) AS replied
    FROM direct_messages m
    JOIN users s ON s.user_id = m.sender_id
    JOIN users r ON r.user_id = m.recipient_id
    WHERE EXTRACT(MONTH FROM m.sent_at) = 5 AND EXTRACT(DAY FROM m.sent_at) BETWEEN 5 AND 11 AND (s.banned_at IS NULL OR s.banned_at > m.sent_at) AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)
)
SELECT sent_on, COUNT(*) AS messages, ROUND(100.0 * COUNT(*) FILTER (WHERE replied) / COUNT(*), 1) AS reply_rate_pct
FROM counted GROUP BY sent_on ORDER BY sent_on;
