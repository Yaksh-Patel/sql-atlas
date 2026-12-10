-- Counts October posts per author first, then LEFT JOINs the counts to the members and turns a missing count into 0 with COALESCE.
WITH post_counts AS (
    SELECT user_id, COUNT(*) AS posts
    FROM posts
    WHERE posted_at >= '2025-10-01'
      AND posted_at <  '2025-11-01'
      AND deleted_at IS NULL
    GROUP BY user_id
),
october AS (
    SELECT u.user_id, COALESCE(pc.posts, 0) AS posts
    FROM users AS u
    LEFT JOIN post_counts AS pc ON pc.user_id = u.user_id
    WHERE u.account_status = 'active'
      AND u.joined_at < '2025-11-01'
)
SELECT CASE WHEN posts = 0 THEN 'none'
            WHEN posts BETWEEN 1 AND 2 THEN 'light'
            ELSE 'regular'
       END AS activity,
       COUNT(*) AS members
FROM october
GROUP BY 1;
