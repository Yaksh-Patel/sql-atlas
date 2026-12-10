-- Puts the November test in WHERE after the LEFT JOIN: a member with no November post has posted_at NULL there, which fails the test, so nobody is returned.
SELECT u.user_id,
       u.handle,
       COUNT(DISTINCT o.post_id) AS october_posts
FROM users u
JOIN posts o
  ON o.user_id = u.user_id
 AND o.posted_at >= '2025-10-01'
 AND o.posted_at <  '2025-11-01'
LEFT JOIN posts n ON n.user_id = u.user_id
WHERE u.account_status = 'active'
  AND n.posted_at >= '2025-11-01'
  AND n.posted_at <  '2025-12-01'
  AND n.post_id IS NULL
GROUP BY u.user_id, u.handle
ORDER BY october_posts DESC, u.user_id;
