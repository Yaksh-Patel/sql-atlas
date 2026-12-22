-- Never narrows the answer to 2025, so growth from 2023 to 2024 competes for a place too.
WITH yearly AS (
    SELECT community_id,
           EXTRACT(YEAR FROM month) AS year,
           SUM(posts) AS posts_2025,
           LAG(SUM(posts)) OVER (PARTITION BY community_id ORDER BY EXTRACT(YEAR FROM month)) AS posts_2024
    FROM community_monthly_posts
    GROUP BY community_id, EXTRACT(YEAR FROM month)
)
SELECT ROW_NUMBER() OVER (ORDER BY 1.0 * y.posts_2025 / y.posts_2024 DESC, y.posts_2025 DESC, c.community_id) AS place,
       c.community_id,
       c.name,
       y.posts_2024,
       y.posts_2025,
       ROUND(100.0 * y.posts_2025 / y.posts_2024 - 100, 1) AS growth_pct
FROM yearly y
JOIN communities c USING (community_id)
WHERE y.posts_2024 >= 100
  AND y.posts_2025 > y.posts_2024
ORDER BY place
LIMIT 3;
