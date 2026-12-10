-- name: Sample
-- checks: The example from the statement: three survey versions with different questions, skipped answers as JSON null, "" and "   ", a false that counts as an answer, and an empty response.
INSERT INTO survey_responses VALUES
    (1,  5003, 1, '2025-03-04 10:12:00', '{"delivery_rating": 5, "plant_condition": "perfect", "comments": "Lovely ferns"}'),
    (2,  5011, 1, '2025-03-06 18:40:00', '{"delivery_rating": 3, "plant_condition": "minor damage", "comments": ""}'),
    (3,  5020, 1, '2025-03-09 09:05:00', '{"delivery_rating": 4, "plant_condition": "", "comments": ""}'),
    (4,  5007, 2, '2025-06-02 12:30:00', '{"delivery_rating": 4, "plant_condition": "perfect", "packaging_rating": null, "heard_from": "friend", "comments": null}'),
    (5,  5031, 2, '2025-06-05 20:15:00', '{"delivery_rating": null, "plant_condition": "damaged", "packaging_rating": 2, "heard_from": "search", "comments": "Pot cracked in transit"}'),
    (6,  5042, 2, '2025-06-11 07:50:00', '{"delivery_rating": 5, "plant_condition": null, "packaging_rating": 5, "heard_from": null, "comments": null}'),
    (7,  5003, 3, '2025-10-01 14:22:00', '{"delivery_rating": 5, "packaging_rating": 4, "heard_from": "instagram", "would_recommend": true, "comments": "   "}'),
    (8,  5050, 3, '2025-10-03 11:00:00', '{"delivery_rating": 2, "packaging_rating": 3, "heard_from": "", "would_recommend": false, "comments": "Late by a week"}'),
    (9,  5058, 3, '2025-10-08 16:45:00', '{"delivery_rating": 4, "packaging_rating": null, "heard_from": "friend", "would_recommend": null, "comments": " "}'),
    (10, 5061, 3, '2025-10-12 19:30:00', '{}');
