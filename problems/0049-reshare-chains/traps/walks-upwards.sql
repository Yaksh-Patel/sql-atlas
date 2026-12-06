-- Joins in the wrong direction: from each post it steps to the post it was reshared from, which for an original is nothing, so every total is 0.
WITH RECURSIVE spread AS (
    SELECT post_id AS root_id, post_id, reshared_from_post_id, 0 AS steps
    FROM posts
    WHERE reshared_from_post_id IS NULL AND deleted_at IS NULL
    UNION ALL
    SELECT s.root_id, p.post_id, p.reshared_from_post_id, s.steps + 1
    FROM spread s
    JOIN posts p ON p.post_id = s.reshared_from_post_id
    WHERE p.deleted_at IS NULL
)
SELECT root_id AS post_id,
       COUNT(*) FILTER (WHERE steps > 0) AS total_reshares,
       MAX(steps) AS longest_chain
FROM spread
GROUP BY root_id;
