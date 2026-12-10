-- Averages the two middle values with / 2 on integers, which drops the half: 22 and 47 give 34, not 34.5.
WITH running AS (
    SELECT genre, minutes_watched,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)                          AS total_plays
    FROM watch_time_histogram
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       (  MIN(minutes_watched) FILTER (WHERE plays_so_far >= (total_plays + 1) / 2)
        + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)
       ) / 2 AS median_minutes
FROM running
GROUP BY genre;
