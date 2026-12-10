-- name: JSON null means skipped
-- checks: Version 2 sends a skipped question as JSON null; jsonb_each returns that as the jsonb value null, not an SQL NULL, so it must not count as answered.
INSERT INTO survey_responses VALUES
    (21, 5100, 2, '2025-07-01 08:00:00', '{"delivery_rating": 4, "plant_condition": null, "packaging_rating": null, "heard_from": "podcast", "comments": null}'),
    (22, 5101, 2, '2025-07-01 09:30:00', '{"delivery_rating": null, "plant_condition": "perfect", "packaging_rating": 3, "heard_from": null, "comments": null}'),
    (23, 5102, 2, '2025-07-02 13:10:00', '{"delivery_rating": 5, "plant_condition": null, "packaging_rating": 4, "heard_from": null, "comments": "Fast"}'),
    (24, 5103, 2, '2025-07-03 17:45:00', '{"delivery_rating": 3, "plant_condition": "minor damage", "packaging_rating": null, "heard_from": "friend", "comments": null}');
