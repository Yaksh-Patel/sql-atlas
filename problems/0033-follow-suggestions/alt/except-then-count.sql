-- List each distinct two-step path, EXCEPT the pairs the user already follows (and themself), then count paths and rank.
WITH real_follows AS (
    SELECT DISTINCT follower_id, followee_id
    FROM follows
    WHERE follower_id <> followee_id
),
paths AS (
    SELECT a.follower_id AS user_id, a.followee_id AS via_id, b.followee_id AS suggested_id
    FROM real_follows a
    JOIN real_follows b ON b.follower_id = a.followee_id
),
allowed AS (
    SELECT user_id, suggested_id FROM paths
    EXCEPT
    SELECT follower_id, followee_id FROM real_follows
    EXCEPT
    SELECT user_id, user_id FROM paths
),
counted AS (
    SELECT p.user_id, p.suggested_id, COUNT(*) AS followed_by_count
    FROM paths p
    JOIN allowed USING (user_id, suggested_id)
    GROUP BY p.user_id, p.suggested_id
    HAVING COUNT(*) >= 2
)
SELECT user_id, suggested_id, followed_by_count, suggestion_rank
FROM (
    SELECT counted.*,
           ROW_NUMBER() OVER (PARTITION BY user_id
                              ORDER BY followed_by_count DESC, suggested_id) AS suggestion_rank
    FROM counted
) ranked
WHERE suggestion_rank <= 3
ORDER BY user_id, suggestion_rank;
