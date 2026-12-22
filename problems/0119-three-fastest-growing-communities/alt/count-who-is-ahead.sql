-- No window function: a community's place is one more than the number that beat it. Growth is compared by cross-multiplying, so nothing is divided until the end.
WITH yearly AS (
    SELECT c.community_id, c.name,
           SUM(CASE WHEN EXTRACT(YEAR FROM m.month) = 2024 THEN m.posts ELSE 0 END) AS posts_2024,
           SUM(CASE WHEN EXTRACT(YEAR FROM m.month) = 2025 THEN m.posts ELSE 0 END) AS posts_2025
    FROM communities c
    JOIN community_monthly_posts m USING (community_id)
    GROUP BY c.community_id, c.name
),
taking_part AS (
    SELECT * FROM yearly WHERE posts_2024 >= 100 AND posts_2025 > posts_2024
)
SELECT 1 + COUNT(b.community_id) AS place,
       a.community_id, a.name, a.posts_2024, a.posts_2025,
       ROUND((a.posts_2025 - a.posts_2024) * 100.0 / a.posts_2024, 1) AS growth_pct
FROM taking_part a
LEFT JOIN taking_part b
       ON b.posts_2025 * a.posts_2024 > a.posts_2025 * b.posts_2024
       OR (b.posts_2025 * a.posts_2024 = a.posts_2025 * b.posts_2024
           AND (b.posts_2025 > a.posts_2025
                OR (b.posts_2025 = a.posts_2025 AND b.community_id < a.community_id)))
GROUP BY a.community_id, a.name, a.posts_2024, a.posts_2025
HAVING COUNT(b.community_id) < 3
ORDER BY place;
