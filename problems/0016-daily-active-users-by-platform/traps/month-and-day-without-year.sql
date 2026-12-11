-- Checks only the month and day numbers, so 10 to 16 June of 2023 or 2025 also counts.
SELECT occurred_at::date AS activity_date, platform, COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE EXTRACT(MONTH FROM occurred_at) = 6 AND EXTRACT(DAY FROM occurred_at) BETWEEN 10 AND 16
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
