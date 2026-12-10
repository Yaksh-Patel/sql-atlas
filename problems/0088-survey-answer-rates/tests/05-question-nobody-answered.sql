-- name: A question nobody answered
-- checks: Every customer skipped comments (null, "" or spaces); it still gets a row with answered 0 and answer_rate 0.0, and its shown count includes the skips.
INSERT INTO survey_responses VALUES
    (51, 5400, 2, '2025-08-01 10:00:00', '{"delivery_rating": 5, "plant_condition": "perfect", "packaging_rating": 4, "heard_from": "friend", "comments": null}'),
    (52, 5401, 2, '2025-08-02 10:00:00', '{"delivery_rating": 4, "plant_condition": "perfect", "packaging_rating": 4, "heard_from": "search", "comments": null}'),
    (53, 5402, 1, '2025-03-20 10:00:00', '{"delivery_rating": 3, "plant_condition": "minor damage", "comments": ""}'),
    (54, 5403, 3, '2025-11-10 10:00:00', '{"delivery_rating": 5, "packaging_rating": 5, "heard_from": "podcast", "would_recommend": true, "comments": "  "}');
