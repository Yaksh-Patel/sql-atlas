-- Dedups the pair with LEAST/GREATEST but never drops self-follows: a self-follow row "follows back" itself.
SELECT DISTINCT LEAST(f1.follower_id, f1.followee_id)    AS user_a,
                GREATEST(f1.follower_id, f1.followee_id) AS user_b
FROM follows f1
JOIN follows f2
  ON f2.follower_id = f1.followee_id
 AND f2.followee_id = f1.follower_id
ORDER BY user_a, user_b;
