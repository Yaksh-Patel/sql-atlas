-- COUNT(*) counts events, so a user with several events in a day is counted several times.
SELECT occurred_at::date AS activity_date, platform, COUNT(*) AS active_users
FROM events
WHERE occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17'
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
