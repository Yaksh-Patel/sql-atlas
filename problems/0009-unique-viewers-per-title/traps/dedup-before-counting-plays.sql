-- De-duplicates viewer-title pairs first, then counts plays from the de-duplicated rows: rewatches vanish from the play count.
SELECT t.title_id, t.name, COUNT(DISTINCT v.viewer_id) AS unique_viewers, COUNT(v.viewer_id) AS plays
FROM titles t
LEFT JOIN (SELECT DISTINCT viewer_id, title_id FROM plays) v ON v.title_id = t.title_id
GROUP BY t.title_id, t.name;
