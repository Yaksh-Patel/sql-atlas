-- Unnests just the keys with jsonb_object_keys, reads each tally with ->> (NULL for JSON null), and keeps the rows that equal the community's MAX over a window.
WITH totals AS (
    SELECT p.community_id,
           k.reaction,
           SUM((p.reactions ->> k.reaction)::int) AS total
    FROM posts AS p
    CROSS JOIN LATERAL jsonb_object_keys(p.reactions) AS k(reaction)
    GROUP BY p.community_id, k.reaction
),
with_best AS (
    SELECT community_id,
           reaction,
           total,
           MAX(total) OVER (PARTITION BY community_id) AS best
    FROM totals
    WHERE total > 0
)
SELECT c.community_id,
       c.name,
       w.reaction,
       w.total
FROM with_best AS w
JOIN communities AS c ON c.community_id = w.community_id
WHERE w.total = w.best
ORDER BY c.community_id, w.reaction;
