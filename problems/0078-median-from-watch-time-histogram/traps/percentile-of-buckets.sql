-- PERCENTILE_CONT over the bucket rows takes the median of the distinct minute values, as if every bucket held one play, ignoring the counts.
SELECT genre,
       SUM(plays) AS total_plays,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes_watched)::numeric AS median_minutes
FROM watch_time_histogram
GROUP BY genre;
