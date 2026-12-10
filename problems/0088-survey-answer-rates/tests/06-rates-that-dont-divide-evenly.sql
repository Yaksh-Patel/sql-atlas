-- name: Rates that don't divide evenly
-- checks: 1 of 3, 4 of 7, 5 of 7 and 6 of 7 answered: the rate needs decimal division (33.3, 57.1, 71.4, 85.7), not whole-number division.
INSERT INTO survey_responses VALUES
    (61, 5500, 3, '2025-12-01 08:00:00', '{"delivery_rating": 5, "packaging_rating": 4, "heard_from": "friend", "would_recommend": true, "comments": "Healthy plants"}'),
    (62, 5501, 3, '2025-12-01 09:00:00', '{"delivery_rating": 4, "packaging_rating": null, "heard_from": "", "would_recommend": false, "comments": ""}'),
    (63, 5502, 3, '2025-12-02 10:00:00', '{"delivery_rating": 3, "packaging_rating": 3, "heard_from": "search", "would_recommend": null, "comments": " "}'),
    (64, 5503, 3, '2025-12-02 11:00:00', '{"delivery_rating": 5, "packaging_rating": 2, "heard_from": "", "would_recommend": true}'),
    (65, 5504, 3, '2025-12-03 12:00:00', '{"delivery_rating": null, "packaging_rating": 5, "heard_from": "podcast", "would_recommend": false}'),
    (66, 5505, 3, '2025-12-03 13:00:00', '{"delivery_rating": 4, "packaging_rating": null, "heard_from": null, "would_recommend": true}'),
    (67, 5506, 3, '2025-12-04 14:00:00', '{"delivery_rating": 2, "packaging_rating": 4, "heard_from": "friend", "would_recommend": true}');
