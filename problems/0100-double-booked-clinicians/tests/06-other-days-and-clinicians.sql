-- name: Other days and other clinicians
-- checks: Slots at the same clock time on different days, or with different clinicians, never clash; only slots of one clinician that overlap in time do, including two on the last evening of a year.
INSERT INTO appointments VALUES
    (5501, 1601, 150, 'completed', '2024-12-31 18:00:00', 60),
    (5502, 1602, 150, 'completed', '2025-01-02 18:00:00', 60),
    (5503, 1603, 151, 'completed', '2024-12-31 18:00:00', 60),
    (5504, 1604, 151, 'completed', '2024-12-31 18:30:00', 15),
    (5505, 1605, 152, 'completed', '2024-12-31 18:15:00', 30),
    (5506, 1606, 150, 'completed', '2024-12-31 18:45:00', 60),
    (5507, 1607, 152, 'completed', '2025-01-02 18:30:00', 30);
