-- Reduce to one row per date, platform and user first, then count rows.
WITH active AS (
    SELECT DISTINCT occurred_at::date AS activity_date, platform, user_id
    FROM events
    WHERE occurred_at >= TIMESTAMP '2024-06-10 00:00:00'
      AND occurred_at <  TIMESTAMP '2024-06-17 00:00:00'
)
SELECT activity_date, platform, COUNT(*) AS active_users
FROM active
GROUP BY activity_date, platform
ORDER BY activity_date, platform;
