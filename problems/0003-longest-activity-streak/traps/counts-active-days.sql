-- Counts all active dates, ignoring whether they are consecutive.
SELECT user_id, MIN(occurred_at::date) AS streak_start, COUNT(DISTINCT occurred_at::date) AS streak_days
FROM events
GROUP BY user_id
ORDER BY streak_days DESC, user_id;
