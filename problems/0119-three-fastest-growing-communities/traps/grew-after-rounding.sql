-- Tests the rounded percentage for growth: a big community that gained a few posts shows 0.0 and is dropped.
WITH yearly AS (
    SELECT community_id,
           SUM(posts) FILTER (WHERE month >= '2024-01-01' AND month < '2025-01-01') AS posts_2024,
           SUM(posts) FILTER (WHERE month >= '2025-01-01' AND month < '2026-01-01') AS posts_2025
    FROM community_monthly_posts
    GROUP BY community_id
),
placed AS (
    SELECT community_id, posts_2024, posts_2025,
           100.0 * (posts_2025 - posts_2024) / posts_2024 AS growth,
           ROW_NUMBER() OVER (
               ORDER BY 100.0 * (posts_2025 - posts_2024) / posts_2024 DESC,
                        posts_2025 DESC,
                        community_id
           ) AS place
    FROM yearly
    WHERE posts_2024 >= 100
      AND ROUND(100.0 * (posts_2025 - posts_2024) / posts_2024, 1) > 0
)
SELECT p.place,
       p.community_id,
       c.name,
       p.posts_2024,
       p.posts_2025,
       ROUND(p.growth, 1) AS growth_pct
FROM placed p
JOIN communities c ON c.community_id = p.community_id
WHERE p.place <= 3
ORDER BY p.place;
