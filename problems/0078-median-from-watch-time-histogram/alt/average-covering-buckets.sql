-- Each bucket covers the play positions plays_so_far - plays + 1 to plays_so_far; averages the minutes of the non-empty buckets that cover either middle position (one bucket when both middles share it).
WITH running AS (
    SELECT genre, minutes_watched, plays,
           SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far,
           SUM(plays) OVER (PARTITION BY genre)                          AS total_plays
    FROM watch_time_histogram
),
middles AS (
    SELECT *, (total_plays + 1) / 2 AS lo_pos, total_plays / 2 + 1 AS hi_pos
    FROM running
)
SELECT genre,
       MAX(total_plays) AS total_plays,
       AVG(minutes_watched) FILTER (
           WHERE plays > 0
             AND ((plays_so_far - plays < lo_pos AND plays_so_far >= lo_pos)
               OR (plays_so_far - plays < hi_pos AND plays_so_far >= hi_pos))
       ) AS median_minutes
FROM middles
GROUP BY genre;
