-- FULL JOIN of the quarters: viewers who only started watching in the second quarter are added as moves from none.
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
    GROUP BY p.viewer_id, date_trunc('quarter', p.started_at), t.genre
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
SELECT COALESCE(q1.genre, 'none') AS from_genre,
       COALESCE(q2.genre, 'none') AS to_genre,
       COUNT(*)                   AS viewers
FROM (SELECT * FROM main_genre WHERE quarter = '2025-01-01') q1
FULL JOIN (SELECT * FROM main_genre WHERE quarter = '2025-04-01') q2
       ON q2.viewer_id = q1.viewer_id
GROUP BY COALESCE(q1.genre, 'none'), COALESCE(q2.genre, 'none')
ORDER BY from_genre, viewers DESC, to_genre;
