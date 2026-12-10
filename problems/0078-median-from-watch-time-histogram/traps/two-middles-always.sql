-- Always averages positions n/2 and n/2 + 1; for an odd total that is the play just below the middle and the middle one, not the middle alone.
WITH running AS (
    SELECT genre, minutes_watched,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)                          AS total_plays
    FROM watch_time_histogram
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       (  MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 AND total_plays > 0)
        + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)
       ) / 2.0 AS median_minutes
FROM running
GROUP BY genre;
