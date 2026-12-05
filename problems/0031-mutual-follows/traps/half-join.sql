-- Joins on only one column: it checks that the followee follows somebody, not that they follow back.
SELECT DISTINCT f1.follower_id AS user_a, f1.followee_id AS user_b
FROM follows f1
JOIN follows f2
  ON f2.follower_id = f1.followee_id
WHERE f1.follower_id < f1.followee_id
ORDER BY user_a, user_b;
