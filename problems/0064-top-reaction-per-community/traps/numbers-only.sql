-- Uses jsonb_each and keeps only tallies whose jsonb type is number (casting a JSON string to int fails), so counts the old app stored as strings like "4" are dropped.
WITH totals AS (
    SELECT p.community_id,
           e.key AS reaction,
           SUM(e.value::int) AS total
    FROM posts AS p
    CROSS JOIN LATERAL jsonb_each(p.reactions) AS e
    WHERE jsonb_typeof(e.value) = 'number'
    GROUP BY p.community_id, e.key
    HAVING SUM(e.value::int) > 0
),
ranked AS (
    SELECT community_id,
           reaction,
           total,
           RANK() OVER (PARTITION BY community_id ORDER BY total DESC) AS rnk
    FROM totals
)
SELECT c.community_id,
       c.name,
       rk.reaction,
       rk.total
FROM ranked AS rk
JOIN communities AS c ON c.community_id = rk.community_id
WHERE rk.rnk = 1
ORDER BY c.community_id, rk.reaction;
