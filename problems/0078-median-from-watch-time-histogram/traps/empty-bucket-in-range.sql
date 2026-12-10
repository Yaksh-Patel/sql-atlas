-- Averages every bucket whose position range overlaps the middle positions, but an empty bucket's "range" sits between its neighbours, so a 0-play bucket next to the middle gets averaged in.
WITH running AS (
    SELECT genre, minutes_watched, plays,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)                          AS total_plays
    FROM watch_time_histogram
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       AVG(minutes_watched) FILTER (
           WHERE plays_so_far >= (total_plays + 1) / 2
             AND plays_so_far - plays < total_plays / 2 + 1
             AND total_plays > 0
       ) AS median_minutes
FROM running
GROUP BY genre;
