-- ROW_NUMBER gives tied reactions different numbers, so only one of them (here the alphabetically first) is kept.
WITH totals AS (
    SELECT p.community_id,
           r.reaction,
           SUM(r.tally::int) AS total
    FROM posts AS p
    CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally)
    GROUP BY p.community_id, r.reaction
    HAVING SUM(r.tally::int) > 0
),
ranked AS (
    SELECT community_id,
           reaction,
           total,
           ROW_NUMBER() OVER (PARTITION BY community_id ORDER BY total DESC, reaction) AS rnk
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
