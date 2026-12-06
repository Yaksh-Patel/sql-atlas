-- Uses RANK() instead of ROW_NUMBER(): equal counts share a number, so a tie at third place keeps more than three suggestions.
WITH real_follows AS (
    SELECT DISTINCT follower_id, followee_id FROM follows WHERE follower_id <> followee_id
),
candidates AS (
    SELECT me.follower_id AS user_id, theirs.followee_id AS suggested_id,
           COUNT(DISTINCT me.followee_id) AS followed_by_count
    FROM real_follows me
    JOIN real_follows theirs ON theirs.follower_id = me.followee_id
    WHERE theirs.followee_id <> me.follower_id
      AND NOT EXISTS (SELECT 1 FROM real_follows already
                      WHERE already.follower_id = me.follower_id
                        AND already.followee_id = theirs.followee_id)
    GROUP BY me.follower_id, theirs.followee_id
    HAVING COUNT(DISTINCT me.followee_id) >= 2
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC) AS suggestion_rank
    FROM candidates
)
SELECT user_id, suggested_id, followed_by_count, suggestion_rank
FROM ranked WHERE suggestion_rank <= 3
ORDER BY user_id, suggestion_rank, suggested_id;
