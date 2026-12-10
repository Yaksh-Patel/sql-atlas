-- Uses BETWEEN with the month's first and last dates: the last date means midnight at its start, so posts later on 31 October and 30 November are missed.
SELECT u.user_id,
       u.handle,
       COUNT(*) AS october_posts
FROM users u
JOIN posts o
  ON o.user_id = u.user_id
 AND o.posted_at BETWEEN '2025-10-01' AND '2025-10-31'
LEFT JOIN posts n
  ON n.user_id = u.user_id
 AND n.posted_at BETWEEN '2025-11-01' AND '2025-11-30'
WHERE u.account_status = 'active'
  AND n.post_id IS NULL
GROUP BY u.user_id, u.handle
ORDER BY october_posts DESC, u.user_id;
