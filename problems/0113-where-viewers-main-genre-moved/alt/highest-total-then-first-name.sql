-- No window function: find each viewer's highest genre total per quarter, then take the alphabetically first genre that reaches it.
WITH genre_time AS (
    SELECT p.viewer_id,
           date_trunc('quarter', p.started_at) AS q,
           t.genre,
           SUM(p.seconds_watched) AS watched
    FROM plays p
    JOIN titles t ON t.title_id = p.title_id
    WHERE p.started_at >= '2025-01-01'
      AND p.started_at <  '2025-07-01'
      AND p.seconds_watched > 0
    GROUP BY 1, 2, 3
),
best AS (
    SELECT viewer_id, q, MAX(watched) AS watched
    FROM genre_time
    GROUP BY viewer_id, q
),
main_genre AS (
    SELECT viewer_id, q, MIN(g.genre) AS genre
    FROM genre_time g
    JOIN best b USING (viewer_id, q, watched)
    GROUP BY viewer_id, q
)
SELECT a.genre AS from_genre,
       COALESCE(b.genre, 'none') AS to_genre,
       COUNT(*) AS viewers
FROM (SELECT * FROM main_genre WHERE q = '2025-01-01') a
LEFT JOIN (SELECT * FROM main_genre WHERE q = '2025-04-01') b USING (viewer_id)
GROUP BY 1, 2
ORDER BY from_genre, viewers DESC, to_genre;
