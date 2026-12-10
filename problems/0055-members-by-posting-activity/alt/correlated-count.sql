-- Counts each member's October posts with a correlated subquery inside the CTE: COUNT over no rows is 0, so no join is needed.
WITH october AS (
    SELECT u.user_id,
           (SELECT COUNT(*)
            FROM posts AS p
            WHERE p.user_id = u.user_id
              AND p.posted_at >= '2025-10-01'
              AND p.posted_at <  '2025-11-01'
              AND p.deleted_at IS NULL) AS posts
    FROM users AS u
    WHERE u.account_status = 'active'
      AND u.joined_at < '2025-11-01'
)
SELECT CASE WHEN posts = 0 THEN 'none'
            WHEN posts <= 2 THEN 'light'
            ELSE 'regular'
       END AS activity,
       COUNT(*) AS members
FROM october
GROUP BY 1;
