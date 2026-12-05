-- One scalar subquery per count; a title with no plays gets 0 from COUNT over no rows.
SELECT t.title_id,
       t.name,
       (SELECT COUNT(DISTINCT p.viewer_id) FROM plays p WHERE p.title_id = t.title_id) AS unique_viewers,
       (SELECT COUNT(*) FROM plays p WHERE p.title_id = t.title_id)                    AS plays
FROM titles t;
