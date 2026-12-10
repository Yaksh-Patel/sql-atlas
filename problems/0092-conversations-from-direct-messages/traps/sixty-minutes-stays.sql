-- Uses > instead of >=, so a gap of exactly 60 minutes keeps the conversation going instead of starting a new one.
WITH paired AS (
    SELECT message_id,
           LEAST(sender_id, recipient_id)    AS user_a,
           GREATEST(sender_id, recipient_id) AS user_b,
           sent_at
    FROM direct_messages
),
gaps AS (
    SELECT *, sent_at - LAG(sent_at) OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id) AS gap
    FROM paired
),
numbered AS (
    SELECT user_a, user_b, sent_at,
           SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '60 minutes' THEN 1 ELSE 0 END)
               OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id) AS conversation_no
    FROM gaps
)
SELECT user_a, user_b, MIN(sent_at) AS started_at, MAX(sent_at) AS ended_at, COUNT(*) AS messages
FROM numbered
GROUP BY user_a, user_b, conversation_no
ORDER BY user_a, user_b, started_at;
