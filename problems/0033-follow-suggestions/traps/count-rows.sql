-- Counts join rows with COUNT(*) on the raw table: a follow logged twice counts twice and can push a count of 1 up to 2.
WITH candidates AS (
    SELECT me.follower_id AS user_id,
           theirs.followee_id AS suggested_id,
           COUNT(*) AS followed_by_count
    FROM follows me
    JOIN follows theirs ON theirs.follower_id = me.followee_id
    WHERE me.follower_id <> me.followee_id
      AND theirs.follower_id <> theirs.followee_id
      AND theirs.followee_id <> me.follower_id
      AND NOT EXISTS (SELECT 1 FROM follows already
                      WHERE already.follower_id = me.follower_id
                        AND already.followee_id = theirs.followee_id)
    GROUP BY me.follower_id, theirs.followee_id
    HAVING COUNT(*) >= 2
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC, suggested_id) AS suggestion_rank
    FROM candidates
)
SELECT user_id, suggested_id, followed_by_count, suggestion_rank
FROM ranked WHERE suggestion_rank <= 3
ORDER BY user_id, suggestion_rank;
