-- COUNT(*) after a LEFT JOIN counts the all-NULL row of an unplayed title, so it shows 1 play.
SELECT t.title_id, t.name, COUNT(DISTINCT p.viewer_id) AS unique_viewers, COUNT(*) AS plays
FROM titles t
LEFT JOIN plays p ON p.title_id = t.title_id
GROUP BY t.title_id, t.name;
