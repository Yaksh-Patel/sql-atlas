-- name: Days with a single appointment
-- checks: A day with one appointment is one block as long as that slot, including a 240-minute session; windows over a single row still flag it as a block start.
INSERT INTO appointments VALUES
    (5800, 1900, 122, 'completed', '2024-08-05 07:00:00', 240),
    (5801, 1901, 122, 'completed', '2024-08-06 15:45:00', 15),
    (5802, 1902, 123, 'completed', '2024-08-05 12:00:00', 30),
    (5803, 1903, 123, 'cancelled', '2024-08-05 12:30:00', 30),
    (5804, 1904, 123, 'completed', '2024-08-05 13:00:00', 30);
