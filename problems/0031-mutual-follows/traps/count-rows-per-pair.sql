-- Counts rows per pair and expects exactly 2: repeated rows break it both ways, and a doubled self-follow passes.
SELECT LEAST(follower_id, followee_id)    AS user_a,
       GREATEST(follower_id, followee_id) AS user_b
FROM follows
GROUP BY 1, 2
HAVING COUNT(*) = 2
ORDER BY user_a, user_b;
