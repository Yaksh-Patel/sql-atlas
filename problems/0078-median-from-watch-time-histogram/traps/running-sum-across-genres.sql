-- The running sum has no PARTITION BY, so it keeps counting through every genre's buckets and the positions are wrong.
WITH running AS (
    SELECT genre, minutes_watched,
           SUM(plays) OVER (ORDER BY minutes_watched, genre) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)              AS total_plays
    FROM watch_time_histogram
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       (  MIN(minutes_watched) FILTER (WHERE plays_so_far >= (total_plays + 1) / 2)
        + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)
       ) / 2.0 AS median_minutes
FROM running
GROUP BY genre;
