-- Tests only the month number, so October and November posts from 2023 and 2024 count too.
SELECT u.user_id,
       u.handle,
       COUNT(*) AS october_posts
FROM users u
JOIN posts o
  ON o.user_id = u.user_id
 AND EXTRACT(MONTH FROM o.posted_at) = 10
LEFT JOIN posts n
  ON n.user_id = u.user_id
 AND EXTRACT(MONTH FROM n.posted_at) = 11
WHERE u.account_status = 'active'
  AND n.post_id IS NULL
GROUP BY u.user_id, u.handle
ORDER BY october_posts DESC, u.user_id;
