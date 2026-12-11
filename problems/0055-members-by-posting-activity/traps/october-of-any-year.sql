-- Picks October by month number alone, so posts from October of another year count too.
WITH october AS (
    SELECT u.user_id, COUNT(p.post_id) AS posts
    FROM users AS u
    LEFT JOIN posts AS p
           ON p.user_id = u.user_id
          AND EXTRACT(MONTH FROM p.posted_at) = 10
          AND p.deleted_at IS NULL
    WHERE u.account_status = 'active'
      AND u.joined_at < '2025-11-01'
    GROUP BY u.user_id
)
SELECT CASE WHEN posts = 0 THEN 'none' WHEN posts <= 2 THEN 'light' ELSE 'regular' END AS activity,
       COUNT(*) AS members
FROM october
GROUP BY 1;
