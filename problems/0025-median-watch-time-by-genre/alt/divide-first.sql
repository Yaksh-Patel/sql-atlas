-- Converts each play to minutes before taking the percentile, and drops all-unknown genres with HAVING instead of WHERE.
SELECT t.genre,
       COUNT(p.seconds_watched) AS plays,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched / 60.0)::numeric, 2) AS median_minutes,
       ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY p.seconds_watched / 60.0)::numeric, 2) AS p90_minutes
FROM titles t
JOIN plays p USING (title_id)
GROUP BY t.genre
HAVING COUNT(p.seconds_watched) > 0;
