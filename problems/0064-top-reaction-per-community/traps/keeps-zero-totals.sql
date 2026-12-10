-- Turns NULL totals into 0 but never checks for 0: a community whose reactions all total 0 still gets rows, every reaction tied at 0.
WITH totals AS (
    SELECT p.community_id,
           r.reaction,
           COALESCE(SUM(r.tally::int), 0) AS total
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
