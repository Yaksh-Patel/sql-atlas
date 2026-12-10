-- name: Empty and all-space strings
-- checks: Versions 1 and 3 send a skipped text question as "" or as a string of spaces; neither is an answer, while text with spaces around real words is.
INSERT INTO survey_responses VALUES
    (31, 5200, 1, '2025-04-01 10:00:00', '{"delivery_rating": 4, "plant_condition": "", "comments": ""}'),
    (32, 5201, 1, '2025-04-02 11:00:00', '{"delivery_rating": 5, "plant_condition": "perfect", "comments": "  "}'),
    (33, 5202, 3, '2025-11-03 12:00:00', '{"delivery_rating": 3, "packaging_rating": 4, "heard_from": "    ", "would_recommend": true, "comments": " Great moss "}'),
    (34, 5203, 3, '2025-11-04 13:00:00', '{"delivery_rating": 2, "packaging_rating": 2, "heard_from": "search", "would_recommend": false, "comments": "     "}'),
    (35, 5204, 3, '2025-11-05 14:00:00', '{"delivery_rating": 4, "packaging_rating": 5, "heard_from": " ", "would_recommend": true, "comments": "ok"}');
