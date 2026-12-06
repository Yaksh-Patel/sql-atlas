-- Walks through every post and only drops deleted rows at the end: reshares beneath a deleted post still count, and a deleted original with live reshares still appears.
WITH RECURSIVE spread AS (
    SELECT post_id AS root_id, post_id, 0 AS steps, deleted_at
    FROM posts
    WHERE reshared_from_post_id IS NULL
    UNION ALL
    SELECT s.root_id, p.post_id, s.steps + 1, p.deleted_at
    FROM spread s
    JOIN posts p ON p.reshared_from_post_id = s.post_id
)
SELECT root_id AS post_id,
       COUNT(*) FILTER (WHERE steps > 0) AS total_reshares,
       MAX(steps) AS longest_chain
FROM spread
WHERE deleted_at IS NULL
GROUP BY root_id;
