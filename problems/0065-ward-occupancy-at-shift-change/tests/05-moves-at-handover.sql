-- name: Moves between wards at handover
-- checks: A patient moved from one ward to another exactly at a shift change is counted once, on the new ward; a move between handovers is counted on whichever ward they are on.
INSERT INTO wards VALUES
    (21, 'Oak'),
    (22, 'Pine'),
    (23, 'Yew');
INSERT INTO stays VALUES
    (20401, 1402, 21, '2025-01-20 10:00:00', '2025-01-20 15:00:00'),
    (20402, 1402, 22, '2025-01-20 15:00:00', '2025-01-21 07:00:00'),
    (20403, 1402, 23, '2025-01-21 07:00:00', NULL),
    (20404, 1409, 22, '2025-01-19 16:30:00', '2025-01-20 23:00:00'),
    (20405, 1409, 21, '2025-01-20 23:00:00', '2025-01-21 14:45:00'),
    (20406, 1409, 23, '2025-01-21 14:45:00', '2025-01-22 11:00:00'),
    (20407, 1416, 21, '2025-01-20 06:00:00', '2025-01-21 15:00:00');
INSERT INTO report_period VALUES
    ('2025-01-20', '2025-01-21');
