-- No DISTINCT: a follow logged twice matches twice, so the pair is listed twice.
SELECT f1.follower_id AS user_a, f1.followee_id AS user_b
FROM follows f1
JOIN follows f2
  ON f2.follower_id = f1.followee_id
 AND f2.followee_id = f1.follower_id
WHERE f1.follower_id < f1.followee_id
ORDER BY user_a, user_b;
