-- Adds up each viewer's plays in the genre first, so the percentiles are over viewers' total time, not over single plays.
WITH per_viewer AS (
    SELECT t.genre, p.viewer_id, COUNT(*) AS plays, SUM(p.seconds_watched) AS secs
    FROM plays p
    JOIN titles t ON t.title_id = p.title_id
    WHERE p.seconds_watched IS NOT NULL
    GROUP BY t.genre, p.viewer_id
)
SELECT genre,
       SUM(plays) AS plays,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY secs) / 60)::numeric, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY secs) / 60)::numeric, 2) AS p90_minutes
FROM per_viewer
GROUP BY genre;
