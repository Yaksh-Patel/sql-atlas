-- Rules out any post from 1 November onwards, so members who were quiet in November but came back in December are missed.
SELECT u.user_id,
       u.handle,
       COUNT(*) AS october_posts
FROM users u
JOIN posts o
  ON o.user_id = u.user_id
 AND o.posted_at >= '2025-10-01'
 AND o.posted_at <  '2025-11-01'
LEFT JOIN posts n
  ON n.user_id = u.user_id
 AND n.posted_at >= '2025-11-01'
WHERE u.account_status = 'active'
  AND n.post_id IS NULL
GROUP BY u.user_id, u.handle
ORDER BY october_posts DESC, u.user_id;
