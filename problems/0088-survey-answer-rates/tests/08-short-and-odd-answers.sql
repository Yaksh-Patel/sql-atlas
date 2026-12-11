-- name: Short and odd answers
-- checks: Text such as "none", "n/a", "-", "null" and "?" is an answer: only JSON null and empty or all-space strings are skips.
INSERT INTO survey_responses VALUES
    (71, 5600, 3, '2025-11-12 09:00:00', '{"delivery_rating": 5, "packaging_rating": 4, "heard_from": "friend", "would_recommend": true, "comments": "none"}'),
    (72, 5601, 3, '2025-11-12 10:00:00', '{"delivery_rating": 4, "packaging_rating": 4, "heard_from": "search", "would_recommend": true, "comments": "n/a"}'),
    (73, 5602, 3, '2025-11-13 11:00:00', '{"delivery_rating": 3, "packaging_rating": 5, "heard_from": "podcast", "would_recommend": false, "comments": "-"}'),
    (74, 5603, 3, '2025-11-13 12:00:00', '{"delivery_rating": 5, "packaging_rating": 5, "heard_from": "friend", "would_recommend": true, "comments": "null"}'),
    (75, 5604, 3, '2025-11-14 13:00:00', '{"delivery_rating": 2, "packaging_rating": 3, "heard_from": "newsletter", "would_recommend": false, "comments": "?"}'),
    (76, 5605, 3, '2025-11-14 14:00:00', '{"delivery_rating": 4, "packaging_rating": 4, "heard_from": "instagram", "would_recommend": true, "comments": ""}');
