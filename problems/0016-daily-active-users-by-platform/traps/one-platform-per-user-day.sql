-- Deduplicates users per date, ignoring platform: a user on two platforms that day counts only on the first one.
WITH first_event AS (
    SELECT DISTINCT ON (user_id, occurred_at::date)
           user_id, platform, occurred_at::date AS activity_date
    FROM events
    WHERE occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17'
    ORDER BY user_id, occurred_at::date, occurred_at
)
SELECT activity_date, platform, COUNT(*) AS active_users
FROM first_event
GROUP BY activity_date, platform
ORDER BY activity_date, platform;
