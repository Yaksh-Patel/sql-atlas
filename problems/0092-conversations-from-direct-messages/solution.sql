WITH paired AS (
    SELECT message_id,
           LEAST(sender_id, recipient_id)    AS user_a,
           GREATEST(sender_id, recipient_id) AS user_b,
           sent_at,
           LAG(sent_at) OVER (PARTITION BY LEAST(sender_id, recipient_id), GREATEST(sender_id, recipient_id)
                              ORDER BY sent_at, message_id) AS prev_sent_at
    FROM direct_messages
),
numbered AS (
    -- The pair's first message, or one after 60 minutes or more of quiet, starts a conversation.
    SELECT user_a, user_b, sent_at,
           SUM(CASE WHEN prev_sent_at IS NULL OR sent_at - prev_sent_at >= INTERVAL '60 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id) AS conversation_no
    FROM paired
)
SELECT user_a,
       user_b,
       MIN(sent_at) AS started_at,
       MAX(sent_at) AS ended_at,
       COUNT(*)     AS messages
FROM numbered
GROUP BY user_a, user_b, conversation_no
ORDER BY user_a, user_b, started_at;
