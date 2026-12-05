-- BETWEEN on a timestamp: '2024-06-16' means midnight, so almost all of 16 June is dropped.
SELECT occurred_at::date AS activity_date, platform, COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE occurred_at BETWEEN '2024-06-10' AND '2024-06-16'
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
