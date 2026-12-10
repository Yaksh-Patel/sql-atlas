-- name: Questions from one version only
-- checks: would_recommend exists only in version 3 and plant_condition only in versions 1 and 2; a response from another version never showed them, so it doesn't count in shown.
INSERT INTO survey_responses VALUES
    (41, 5300, 1, '2025-03-15 09:00:00', '{"delivery_rating": 5, "plant_condition": "perfect", "comments": "Thanks"}'),
    (42, 5301, 1, '2025-03-16 09:00:00', '{"delivery_rating": 4, "plant_condition": "perfect", "comments": ""}'),
    (43, 5302, 2, '2025-06-20 09:00:00', '{"delivery_rating": 4, "plant_condition": "damaged", "packaging_rating": 1, "heard_from": "friend", "comments": null}'),
    (44, 5303, 3, '2025-10-20 09:00:00', '{"delivery_rating": 5, "packaging_rating": 5, "heard_from": "instagram", "would_recommend": true, "comments": null}'),
    (45, 5304, 3, '2025-10-21 09:00:00', '{"delivery_rating": 3, "packaging_rating": 4, "heard_from": "search", "would_recommend": false, "comments": "Bigger pots please"}'),
    (46, 5305, 3, '2025-10-22 09:00:00', '{"delivery_rating": 4, "packaging_rating": 4, "heard_from": "friend", "would_recommend": true, "comments": "   "}'),
    (47, 5306, 3, '2025-10-23 09:00:00', '{}');
