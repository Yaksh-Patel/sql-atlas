-- Aggregates first, then LEFT JOINs, but leaves unplayed titles with NULL counts instead of 0.
SELECT t.title_id, t.name, c.unique_viewers, c.plays
FROM titles t
LEFT JOIN (
    SELECT title_id, COUNT(DISTINCT viewer_id) AS unique_viewers, COUNT(*) AS plays
    FROM plays
    GROUP BY title_id
) c ON c.title_id = t.title_id;
