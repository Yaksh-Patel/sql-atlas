-- name: Sample
-- checks: The example from the statement: a part overlap, two slots booked for the same start, a slot inside a longer one, a later booking that starts earlier, back-to-back slots, a clash with a cancelled appointment, and the same time on another day or with another clinician.
INSERT INTO appointments VALUES
    (5009, 1041, 103, 'scheduled', '2025-03-05 11:00:00', 45),
    (5001, 1012, 101, 'completed', '2025-03-03 09:00:00', 30),
    (5006, 1077, 102, 'no_show',   '2025-03-03 14:00:00', 60),
    (5002, 1030, 101, 'completed', '2025-03-03 09:15:00', 30),
    (5012, 1102, 101, 'completed', '2025-03-03 09:00:00', 30),
    (5003, 1018, 101, 'completed', '2025-03-03 09:45:00', 15),
    (5004, 1055, 101, 'cancelled', '2025-03-03 10:00:00', 30),
    (5011, 1093, 103, 'scheduled', '2025-03-05 10:30:00', 60),
    (5005, 1061, 101, 'completed', '2025-03-03 10:15:00', 15),
    (5007, 1084, 102, 'completed', '2025-03-03 14:30:00', 15),
    (5008, 1019, 102, 'completed', '2025-03-04 14:00:00', 30),
    (5013, 1120, 104, 'completed', '2025-03-03 09:00:00', 30),
    (5010, 1066, 103, 'scheduled', '2025-03-05 11:45:00', 30);
