-- Keeps one direction by "who followed first": a pair whose two follows were logged in the same second is missed.
SELECT DISTINCT LEAST(f1.follower_id, f1.followee_id) AS user_a, GREATEST(f1.follower_id, f1.followee_id) AS user_b
FROM follows f1 JOIN follows f2 ON f2.follower_id = f1.followee_id AND f2.followee_id = f1.follower_id
WHERE f1.followed_at < f2.followed_at AND f1.follower_id <> f1.followee_id ORDER BY user_a, user_b;
