-- No DISTINCT: counts plays as viewers, so a viewer who rewatches is counted once per play.
SELECT t.title_id, t.name, COUNT(p.viewer_id) AS unique_viewers, COUNT(p.play_id) AS plays
FROM titles t
LEFT JOIN plays p ON p.title_id = t.title_id
GROUP BY t.title_id, t.name;
