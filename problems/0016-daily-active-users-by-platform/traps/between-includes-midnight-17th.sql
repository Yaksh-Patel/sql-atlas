-- "Fixes" the last day with BETWEEN ... '2024-06-17', which also takes events at exactly midnight on 17 June.
SELECT occurred_at::date AS activity_date, platform, COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE occurred_at BETWEEN '2024-06-10' AND '2024-06-17'
GROUP BY occurred_at::date, platform
ORDER BY activity_date, platform;
