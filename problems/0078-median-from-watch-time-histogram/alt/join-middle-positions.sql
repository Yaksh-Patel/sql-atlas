-- Works out each genre's two middle positions first, then LEFT JOINs each to the bucket whose range of positions contains it.
WITH buckets AS (
    SELECT genre, minutes_watched,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) - plays + 1 AS first_pos,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched)             AS last_pos
    FROM watch_time_histogram
),
genres AS (
    SELECT genre, SUM(plays) AS total_plays
    FROM watch_time_histogram
    GROUP BY genre
)
SELECT g.genre,
       g.total_plays,
       (lo.minutes_watched + hi.minutes_watched) / 2.0 AS median_minutes
FROM genres g
LEFT JOIN buckets lo ON lo.genre = g.genre
                    AND (g.total_plays + 1) / 2 BETWEEN lo.first_pos AND lo.last_pos
LEFT JOIN buckets hi ON hi.genre = g.genre
                    AND g.total_plays / 2 + 1 BETWEEN hi.first_pos AND hi.last_pos;
