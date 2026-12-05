-- Keep each lower-to-higher follow for which the reverse follow exists; DISTINCT folds repeated rows.
SELECT DISTINCT f.follower_id AS user_a, f.followee_id AS user_b
FROM follows f
WHERE f.follower_id < f.followee_id
  AND EXISTS (SELECT 1
              FROM follows r
              WHERE r.follower_id = f.followee_id
                AND r.followee_id = f.follower_id)
ORDER BY user_a, user_b;
