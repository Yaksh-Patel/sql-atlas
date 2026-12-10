-- name: Sample
-- checks: The example from the statement: an admission at 07:00 that counts at 07:00, a discharge at 15:00 that doesn't count at 15:00, a move between wards at 23:00, patients still on a ward, stays outside the period, and a ward with nobody on it.
INSERT INTO wards VALUES
    (10, 'Larch'),
    (11, 'Rowan'),
    (12, 'Hazel');
INSERT INTO stays VALUES
    (20001, 1004, 10, '2025-03-01 10:30:00', '2025-03-03 15:00:00'),
    (20002, 1011, 10, '2025-03-03 07:00:00', '2025-03-04 11:15:00'),
    (20003, 1017, 10, '2025-03-02 19:45:00', NULL),
    (20004, 1023, 10, '2025-03-03 13:30:00', '2025-03-03 23:00:00'),
    (20005, 1023, 11, '2025-03-03 23:00:00', '2025-03-05 09:00:00'),
    (20006, 1030, 11, '2025-03-04 16:20:00', NULL),
    (20007, 1036, 11, '2025-02-27 08:00:00', '2025-03-02 12:00:00'),
    (20008, 1041, 12, '2025-03-05 07:00:00', '2025-03-06 10:00:00'),
    (20009, 1048, 10, '2025-03-04 15:00:00', '2025-03-04 23:00:00');
INSERT INTO report_period VALUES
    ('2025-03-03', '2025-03-04');
