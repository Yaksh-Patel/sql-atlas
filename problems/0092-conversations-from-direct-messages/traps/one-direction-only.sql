-- Partitions by sender and recipient as they stand, so A to B and B to A are two separate threads and a quick reply doesn't keep the other direction's conversation going.
WITH gaps AS (
    SELECT message_id, sender_id, recipient_id, sent_at,
           sent_at - LAG(sent_at) OVER (PARTITION BY sender_id, recipient_id ORDER BY sent_at, message_id) AS gap
    FROM direct_messages
),
numbered AS (
    SELECT sender_id, recipient_id, sent_at,
           SUM(CASE WHEN gap IS NULL OR gap >= INTERVAL '60 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY sender_id, recipient_id ORDER BY sent_at, message_id) AS conversation_no
    FROM gaps
)
SELECT LEAST(sender_id, recipient_id)    AS user_a,
       GREATEST(sender_id, recipient_id) AS user_b,
       MIN(sent_at) AS started_at,
       MAX(sent_at) AS ended_at,
       COUNT(*)     AS messages
FROM numbered
GROUP BY sender_id, recipient_id, conversation_no
ORDER BY user_a, user_b, started_at;
