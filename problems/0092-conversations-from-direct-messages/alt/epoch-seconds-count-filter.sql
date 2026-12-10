-- Measures each gap in seconds with EXTRACT(EPOCH …) and numbers the conversations with a running COUNT(*) FILTER.
WITH gaps AS (
    SELECT message_id,
           LEAST(sender_id, recipient_id)    AS user_a,
           GREATEST(sender_id, recipient_id) AS user_b,
           sent_at,
           EXTRACT(EPOCH FROM sent_at - LAG(sent_at) OVER (
               PARTITION BY LEAST(sender_id, recipient_id), GREATEST(sender_id, recipient_id)
               ORDER BY sent_at, message_id)) AS gap_seconds
    FROM direct_messages
),
numbered AS (
    SELECT user_a, user_b, sent_at,
           COUNT(*) FILTER (WHERE gap_seconds IS NULL OR gap_seconds >= 3600)
               OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id) AS conversation_no
    FROM gaps
)
SELECT user_a, user_b, MIN(sent_at) AS started_at, MAX(sent_at) AS ended_at, COUNT(*) AS messages
FROM numbered
GROUP BY user_a, user_b, conversation_no
ORDER BY user_a, user_b, started_at;
