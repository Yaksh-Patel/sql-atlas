-- jsonb_each keeps the values as jsonb, and #>> '{}' turns a number or a string into text before the cast; the top is found by comparing with the community's MAX in a correlated subquery.
WITH totals AS (
    SELECT p.community_id,
           e.key AS reaction,
           COALESCE(SUM((e.value #>> '{}')::int), 0) AS total
    FROM posts AS p,
         jsonb_each(p.reactions) AS e
    GROUP BY p.community_id, e.key
)
SELECT c.community_id,
       c.name,
       t.reaction,
       t.total
FROM totals AS t
JOIN communities AS c ON c.community_id = t.community_id
WHERE t.total > 0
  AND t.total = (SELECT MAX(t2.total) FROM totals AS t2 WHERE t2.community_id = t.community_id)
ORDER BY c.community_id, t.reaction;
