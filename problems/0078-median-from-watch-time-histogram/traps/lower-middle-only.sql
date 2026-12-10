-- Takes the first bucket whose running total reaches half the plays: right for an odd total, but only the lower middle value for an even one.
WITH running AS (
    SELECT genre, minutes_watched,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)                          AS total_plays
    FROM watch_time_histogram
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2.0 AND total_plays > 0) AS median_minutes
FROM running
GROUP BY genre;
