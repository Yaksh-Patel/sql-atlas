-- The date and deleted filters sit in WHERE after the LEFT JOIN: they reject the NULL-filled rows, so members with no October posts vanish.
WITH october AS (
    SELECT u.user_id, COUNT(p.post_id) AS posts
    FROM users AS u
    LEFT JOIN posts AS p ON p.user_id = u.user_id
    WHERE u.account_status = 'active'
      AND u.joined_at < '2025-11-01'
      AND p.posted_at >= '2025-10-01'
      AND p.posted_at <  '2025-11-01'
      AND p.deleted_at IS NULL
    GROUP BY u.user_id
)
SELECT CASE WHEN posts = 0 THEN 'none' WHEN posts <= 2 THEN 'light' ELSE 'regular' END AS activity,
       COUNT(*) AS members
FROM october
GROUP BY 1;
