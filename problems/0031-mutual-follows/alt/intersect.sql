-- INTERSECT the lower-to-higher follows with the higher-to-lower ones turned around; INTERSECT removes duplicates itself.
SELECT follower_id AS user_a, followee_id AS user_b
FROM follows
WHERE follower_id < followee_id
INTERSECT
SELECT followee_id, follower_id
FROM follows
WHERE followee_id < follower_id
ORDER BY user_a, user_b;
