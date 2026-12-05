-- Sorts by platform first, then date: the right rows in the wrong order.
SELECT occurred_at::date AS activity_date, platform, COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17'
GROUP BY occurred_at::date, platform
ORDER BY platform, activity_date;
