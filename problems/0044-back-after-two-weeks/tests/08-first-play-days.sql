-- name: First play days
-- checks: A player's first play day is not a return, whether it is their only session, one of several that day, or followed by a real return.
INSERT INTO sessions VALUES
    (50804, 3701, '2024-06-01 20:00:00', '2024-06-01 20:40:00'),
    (50801, 3702, '2024-06-03 19:00:00', '2024-06-03 19:30:00'),
    (50806, 3702, '2024-06-20 18:00:00', '2024-06-20 18:45:00'),
    (50803, 3703, '2024-06-05 10:00:00', '2024-06-05 10:30:00'),
    (50802, 3703, '2024-06-05 22:00:00', '2024-06-05 22:40:00'),
    (50805, 3703, '2024-06-11 21:00:00', '2024-06-11 21:30:00');
