-- Never picks one side of the pair, so every mutual pair comes back twice: (A, B) and (B, A).
SELECT DISTINCT f1.follower_id AS user_a, f1.followee_id AS user_b
FROM follows f1
JOIN follows f2
  ON f2.follower_id = f1.followee_id
 AND f2.followee_id = f1.follower_id
WHERE f1.follower_id <> f1.followee_id
ORDER BY user_a, user_b;
