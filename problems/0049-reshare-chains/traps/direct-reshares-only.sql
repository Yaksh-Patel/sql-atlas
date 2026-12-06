-- One self-join counts only the direct reshares: reshares of reshares are never reached, and the chain never looks longer than 1.
SELECT o.post_id,
       COUNT(r.post_id) AS total_reshares,
       CASE WHEN COUNT(r.post_id) > 0 THEN 1 ELSE 0 END AS longest_chain
FROM posts o
LEFT JOIN posts r ON r.reshared_from_post_id = o.post_id AND r.deleted_at IS NULL
WHERE o.reshared_from_post_id IS NULL AND o.deleted_at IS NULL
GROUP BY o.post_id;
