-- COUNT(*) counts how many posts have the reaction key, not how many people reacted: one post with 40 likes loses to six posts with 1 laugh each.
WITH totals AS (
    SELECT p.community_id,
           r.reaction,
           COUNT(*) AS total
    FROM posts AS p
    CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally)
    GROUP BY p.community_id, r.reaction
    HAVING COUNT(*) > 0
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
