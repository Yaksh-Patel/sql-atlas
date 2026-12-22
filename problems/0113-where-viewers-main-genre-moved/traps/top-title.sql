-- Totals watch time per title and takes the genre of the top title: a genre watched across several titles loses to one long title.
WITH genre_time AS (
    SELECT p.viewer_id,
           date_trunc('quarter', p.started_at) AS quarter,
           t.genre,
           SUM(p.seconds_watched) AS watched
    FROM plays p
    JOIN titles t ON t.title_id = p.title_id
    WHERE p.started_at >= '2025-01-01'
      AND p.started_at <  '2025-07-01'
      AND p.seconds_watched > 0
    GROUP BY p.viewer_id, date_trunc('quarter', p.started_at), t.genre, t.title_id
),
ranked AS (
    SELECT viewer_id, quarter, genre,
           ROW_NUMBER() OVER (PARTITION BY viewer_id, quarter
                              ORDER BY watched DESC, genre) AS rn
    FROM genre_time
),
main_genre AS (
    SELECT viewer_id, quarter, genre
    FROM ranked
    WHERE rn = 1
)
SELECT q1.genre                   AS from_genre,
       COALESCE(q2.genre, 'none') AS to_genre,
       COUNT(*)                   AS viewers
FROM main_genre q1
LEFT JOIN main_genre q2
       ON q2.viewer_id = q1.viewer_id
      AND q2.quarter = '2025-04-01'
WHERE q1.quarter = '2025-01-01'
GROUP BY q1.genre, COALESCE(q2.genre, 'none')
ORDER BY from_genre, viewers DESC, to_genre;
