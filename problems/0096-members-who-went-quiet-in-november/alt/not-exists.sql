-- Counts each member's October posts, and rules out November with NOT EXISTS instead of a LEFT JOIN.
SELECT u.user_id,
       u.handle,
       COUNT(*) AS october_posts
FROM users u
JOIN posts o ON o.user_id = u.user_id
WHERE u.account_status = 'active'
  AND o.posted_at >= '2025-10-01'
  AND o.posted_at <  '2025-11-01'
  AND NOT EXISTS (SELECT 1
                  FROM posts n
                  WHERE n.user_id = u.user_id
                    AND n.posted_at >= '2025-11-01'
                    AND n.posted_at <  '2025-12-01')
GROUP BY u.user_id, u.handle
ORDER BY october_posts DESC, u.user_id;
