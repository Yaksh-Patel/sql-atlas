-- Marks the messages that start a conversation, then carries the latest start forward with a running MAX and groups by it.
WITH paired AS (
    SELECT message_id,
           LEAST(sender_id, recipient_id)    AS user_a,
           GREATEST(sender_id, recipient_id) AS user_b,
           sent_at
    FROM direct_messages
),
flagged AS (
    SELECT *,
           LAG(sent_at) OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id) AS prev_sent_at
    FROM paired
),
tagged AS (
    SELECT user_a, user_b, sent_at,
           MAX(CASE WHEN prev_sent_at IS NULL OR sent_at >= prev_sent_at + INTERVAL '1 hour' THEN sent_at END)
               OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id
                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS started_at
    FROM flagged
)
SELECT user_a, user_b, started_at, MAX(sent_at) AS ended_at, COUNT(*) AS messages
FROM tagged
GROUP BY user_a, user_b, started_at
ORDER BY user_a, user_b, started_at;
