-- Takes the top three two-step accounts first and removes already-followed ones afterwards, so a user can end up with fewer than three.
WITH real_follows AS (
    SELECT DISTINCT follower_id, followee_id FROM follows WHERE follower_id <> followee_id
),
candidates AS (
    SELECT me.follower_id AS user_id, theirs.followee_id AS suggested_id,
           COUNT(DISTINCT me.followee_id) AS followed_by_count
    FROM real_follows me
    JOIN real_follows theirs ON theirs.follower_id = me.followee_id
    WHERE theirs.followee_id <> me.follower_id
    GROUP BY me.follower_id, theirs.followee_id
    HAVING COUNT(DISTINCT me.followee_id) >= 2
),
top_three AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC, suggested_id) AS pos
    FROM candidates
),
kept AS (
    SELECT t.user_id, t.suggested_id, t.followed_by_count
    FROM top_three t
    WHERE t.pos <= 3
      AND NOT EXISTS (SELECT 1 FROM real_follows already
                      WHERE already.follower_id = t.user_id
                        AND already.followee_id = t.suggested_id)
)
SELECT user_id, suggested_id, followed_by_count,
       ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC, suggested_id) AS suggestion_rank
FROM kept
ORDER BY user_id, suggestion_rank;
