-- Counts each member's October and November posts in one pass with FILTER, then keeps members with some in October and none in November (HAVING).
SELECT u.user_id,
       u.handle,
       COUNT(*) FILTER (WHERE p.posted_at >= '2025-10-01' AND p.posted_at < '2025-11-01') AS october_posts
FROM users u
JOIN posts p ON p.user_id = u.user_id
WHERE u.account_status = 'active'
GROUP BY u.user_id, u.handle
HAVING COUNT(*) FILTER (WHERE p.posted_at >= '2025-10-01' AND p.posted_at < '2025-11-01') > 0
   AND COUNT(*) FILTER (WHERE p.posted_at >= '2025-11-01' AND p.posted_at < '2025-12-01') = 0
ORDER BY october_posts DESC, u.user_id;
