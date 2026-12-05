SELECT occurred_at::date       AS activity_date,
       platform,
       COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17'
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
