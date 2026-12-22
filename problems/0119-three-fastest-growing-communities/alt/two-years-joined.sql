-- One total per community and year, 2025 joined to 2024, then sorted and cut to three rows; the inner join drops communities missing either year.
WITH yearly AS (
    SELECT community_id, EXTRACT(YEAR FROM month)::int AS year, SUM(posts) AS posts
    FROM community_monthly_posts
    GROUP BY 1, 2
)
SELECT ROW_NUMBER() OVER (ORDER BY 1.0 * cur.posts / prev.posts DESC, cur.posts DESC, c.community_id) AS place,
       c.community_id,
       c.name,
       prev.posts AS posts_2024,
       cur.posts  AS posts_2025,
       ROUND(100.0 * (cur.posts - prev.posts) / prev.posts, 1) AS growth_pct
FROM yearly cur
JOIN yearly prev ON prev.community_id = cur.community_id AND prev.year = cur.year - 1
JOIN communities c ON c.community_id = cur.community_id
WHERE cur.year = 2025
  AND prev.posts >= 100
  AND cur.posts > prev.posts
ORDER BY place
LIMIT 3;
