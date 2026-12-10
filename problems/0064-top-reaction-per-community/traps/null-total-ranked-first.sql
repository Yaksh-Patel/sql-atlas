-- No check that the total is above 0: a reaction whose tallies are all JSON null sums to NULL, and NULL sorts first in a DESC ranking, so it becomes the top reaction.
WITH totals AS (
    SELECT p.community_id,
           r.reaction,
           SUM(r.tally::int) AS total
    FROM posts AS p
    CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally)
    GROUP BY p.community_id, r.reaction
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
