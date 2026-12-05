-- Fold both directions onto one key with LEAST/GREATEST, then require two different followers in the group.
SELECT LEAST(follower_id, followee_id)    AS user_a,
       GREATEST(follower_id, followee_id) AS user_b
FROM follows
WHERE follower_id <> followee_id
GROUP BY 1, 2
HAVING COUNT(DISTINCT follower_id) = 2
ORDER BY user_a, user_b;
