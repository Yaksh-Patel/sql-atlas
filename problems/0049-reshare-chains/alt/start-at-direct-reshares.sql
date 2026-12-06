-- Start the walk at the direct reshares (1 step), then LEFT JOIN it to the originals so those with no counting reshares get 0 and 0.
WITH RECURSIVE spread AS (
    SELECT reshared_from_post_id AS root_id, post_id, 1 AS steps
    FROM posts
    WHERE reshared_from_post_id IS NOT NULL AND deleted_at IS NULL
    UNION ALL
    SELECT s.root_id, p.post_id, s.steps + 1
    FROM spread s
    JOIN posts p ON p.reshared_from_post_id = s.post_id
    WHERE p.deleted_at IS NULL
)
SELECT o.post_id,
       COUNT(s.post_id) AS total_reshares,
       COALESCE(MAX(s.steps), 0) AS longest_chain
FROM posts o
LEFT JOIN spread s ON s.root_id = o.post_id
WHERE o.reshared_from_post_id IS NULL AND o.deleted_at IS NULL
GROUP BY o.post_id;
