-- INNER JOIN drops every title that has no plays instead of reporting it with zeros.
SELECT t.title_id, t.name, COUNT(DISTINCT p.viewer_id) AS unique_viewers, COUNT(*) AS plays
FROM titles t
JOIN plays p ON p.title_id = t.title_id
GROUP BY t.title_id, t.name;
