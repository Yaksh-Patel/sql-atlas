-- DISTINCT ON picks each main genre, then one row per viewer holds both quarters side by side, with no join between them.
WITH genre_time AS (
    SELECT p.viewer_id,
           p.started_at >= '2025-04-01' AS is_q2,
           t.genre,
           SUM(p.seconds_watched) AS watched
    FROM plays p
    JOIN titles t USING (title_id)
    WHERE p.started_at >= '2025-01-01' AND p.started_at < '2025-07-01'
    GROUP BY 1, 2, 3
    HAVING SUM(p.seconds_watched) > 0
),
main_genre AS (
    SELECT DISTINCT ON (viewer_id, is_q2) viewer_id, is_q2, genre
    FROM genre_time
    ORDER BY viewer_id, is_q2, watched DESC, genre
),
per_viewer AS (
    SELECT viewer_id,
           MAX(genre) FILTER (WHERE NOT is_q2) AS from_genre,
           COALESCE(MAX(genre) FILTER (WHERE is_q2), 'none') AS to_genre
    FROM main_genre
    GROUP BY viewer_id
)
SELECT from_genre, to_genre, COUNT(*) AS viewers
FROM per_viewer
WHERE from_genre IS NOT NULL
GROUP BY from_genre, to_genre
ORDER BY from_genre, viewers DESC, to_genre;
