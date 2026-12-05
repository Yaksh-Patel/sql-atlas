-- Count per title inside plays first, then attach every title and turn a missing count into 0.
SELECT t.title_id,
       t.name,
       COALESCE(c.unique_viewers, 0) AS unique_viewers,
       COALESCE(c.plays, 0)          AS plays
FROM titles t
LEFT JOIN (
    SELECT title_id, COUNT(DISTINCT viewer_id) AS unique_viewers, COUNT(*) AS plays
    FROM plays
    GROUP BY title_id
) c ON c.title_id = t.title_id;
