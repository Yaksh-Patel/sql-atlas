-- Work on the raw table with COUNT(DISTINCT) and a LEFT JOIN anti-join, then take each user's top three with LATERAL … LIMIT 3.
WITH users AS (
    SELECT DISTINCT follower_id AS user_id
    FROM follows
)
SELECT u.user_id, top.suggested_id, top.followed_by_count,
       ROW_NUMBER() OVER (PARTITION BY u.user_id
                          ORDER BY top.followed_by_count DESC, top.suggested_id) AS suggestion_rank
FROM users u
CROSS JOIN LATERAL (
    SELECT b.followee_id AS suggested_id,
           COUNT(DISTINCT a.followee_id) AS followed_by_count
    FROM follows a
    JOIN follows b
      ON b.follower_id = a.followee_id
    LEFT JOIN follows x
      ON x.follower_id = u.user_id
     AND x.followee_id = b.followee_id
    WHERE a.follower_id = u.user_id
      AND a.followee_id <> u.user_id
      AND b.followee_id <> b.follower_id
      AND b.followee_id <> u.user_id
      AND x.follower_id IS NULL
    GROUP BY b.followee_id
    HAVING COUNT(DISTINCT a.followee_id) >= 2
    ORDER BY followed_by_count DESC, suggested_id
    LIMIT 3
) top
ORDER BY u.user_id, suggestion_rank;
