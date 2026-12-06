-- Puts the original at step 1 instead of 0, so every longest_chain is one too many and an original nobody reshared shows 1.
WITH RECURSIVE spread AS (
    SELECT post_id AS root_id, post_id, 1 AS steps
    FROM posts
    WHERE reshared_from_post_id IS NULL AND deleted_at IS NULL
    UNION ALL
    SELECT s.root_id, p.post_id, s.steps + 1
    FROM spread s
    JOIN posts p ON p.reshared_from_post_id = s.post_id
    WHERE p.deleted_at IS NULL
)
SELECT root_id AS post_id,
       COUNT(*) FILTER (WHERE steps > 1) AS total_reshares,
       MAX(steps) AS longest_chain
FROM spread
GROUP BY root_id;
