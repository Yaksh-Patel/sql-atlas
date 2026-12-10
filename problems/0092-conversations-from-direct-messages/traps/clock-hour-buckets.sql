-- Groups each pair's messages by clock hour with date_trunc, which cuts a conversation in two wherever it crosses the hour.
SELECT LEAST(sender_id, recipient_id)    AS user_a,
       GREATEST(sender_id, recipient_id) AS user_b,
       MIN(sent_at) AS started_at,
       MAX(sent_at) AS ended_at,
       COUNT(*)     AS messages
FROM direct_messages
GROUP BY LEAST(sender_id, recipient_id), GREATEST(sender_id, recipient_id), date_trunc('hour', sent_at)
ORDER BY user_a, user_b, started_at;
