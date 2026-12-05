-- name: Follow-ups with other clinicians
-- checks: Only an appointment with the same provider counts: a visit to another clinician, or another patient's appointment with the same one, is not a rebooking.
INSERT INTO appointments VALUES
    (5000, 1101, 100, 'no_show',   '2024-09-02 09:00:00'),
    (5001, 1101, 104, 'completed', '2024-09-04 09:00:00'),
    (5002, 1101, 100, 'completed', '2024-09-10 11:30:00'),
    (5003, 1102, 101, 'no_show',   '2024-09-03 15:00:00'),
    (5004, 1102, 102, 'completed', '2024-09-05 15:00:00'),
    (5005, 1103, 102, 'no_show',   '2024-09-04 10:45:00'),
    (5006, 1104, 102, 'completed', '2024-09-06 10:45:00'),
    (5007, 1104, 103, 'completed', '2024-09-09 12:15:00');
