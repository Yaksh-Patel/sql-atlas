-- Starts the walk at the direct reshares and joins it to the originals with an inner join, so originals with no counting reshares disappear instead of showing 0 and 0.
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
       COUNT(*) AS total_reshares,
       MAX(s.steps) AS longest_chain
FROM posts o
JOIN spread s ON s.root_id = o.post_id
WHERE o.reshared_from_post_id IS NULL AND o.deleted_at IS NULL
GROUP BY o.post_id;
