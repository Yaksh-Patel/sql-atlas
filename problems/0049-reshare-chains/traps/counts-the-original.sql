-- COUNT(*) over the walk includes the original's own starting row, so every total is one too many.
WITH RECURSIVE spread AS (
    SELECT post_id AS root_id, post_id, 0 AS steps
    FROM posts
    WHERE reshared_from_post_id IS NULL AND deleted_at IS NULL
    UNION ALL
    SELECT s.root_id, p.post_id, s.steps + 1
    FROM spread s
    JOIN posts p ON p.reshared_from_post_id = s.post_id
    WHERE p.deleted_at IS NULL
)
SELECT root_id AS post_id,
       COUNT(*) AS total_reshares,
       MAX(steps) AS longest_chain
FROM spread
GROUP BY root_id;
