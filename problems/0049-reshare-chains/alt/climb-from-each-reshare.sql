-- Walk upwards instead: climb from every reshare to its original, remembering the distance and whether every post on the way is still up.
WITH RECURSIVE climb AS (
    SELECT post_id AS reshare_id, reshared_from_post_id AS above_id, 1 AS steps,
           deleted_at IS NULL AS still_up
    FROM posts
    WHERE reshared_from_post_id IS NOT NULL
    UNION ALL
    SELECT c.reshare_id, p.reshared_from_post_id, c.steps + 1,
           c.still_up AND p.deleted_at IS NULL
    FROM climb c
    JOIN posts p ON p.post_id = c.above_id
    WHERE p.reshared_from_post_id IS NOT NULL
)
SELECT o.post_id,
       COUNT(c.reshare_id) AS total_reshares,
       COALESCE(MAX(c.steps), 0) AS longest_chain
FROM posts o
LEFT JOIN climb c ON c.above_id = o.post_id AND c.still_up
WHERE o.reshared_from_post_id IS NULL AND o.deleted_at IS NULL
GROUP BY o.post_id;
