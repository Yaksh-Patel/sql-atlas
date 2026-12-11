-- Counts distinct start times as plays: two viewers starting a title in the same second count once.
SELECT t.title_id, t.name, COUNT(DISTINCT p.viewer_id) AS unique_viewers, COUNT(DISTINCT p.started_at) AS plays
FROM titles t LEFT JOIN plays p ON p.title_id = t.title_id
GROUP BY t.title_id, t.name;
