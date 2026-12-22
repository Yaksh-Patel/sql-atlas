-- name: Newcomers and other years
-- checks: Viewers who only started in the second quarter are not in the report, not even as a move from none. Heavy watching in the same months of 2024, or in the second half of 2025, changes nothing.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (505, 'Paper Foxes', 'animation'),
    (506, 'Orbit Nine', 'sci_fi');

INSERT INTO plays VALUES
    (609, 71, 502, '2025-04-15 20:15:00', 4000),
    (608, 72, 503, '2025-05-15 20:15:00', 3800),
    (600, 73, 500, '2024-02-10 20:15:00', 9000),
    (612, 73, 504, '2025-02-10 20:15:00', 1500),
    (611, 73, 504, '2025-05-11 20:15:00', 1400),
    (606, 73, 500, '2024-05-11 20:15:00', 8000),
    (603, 74, 506, '2024-01-20 20:15:00', 7000),
    (601, 74, 505, '2025-04-22 20:15:00', 2000),
    (602, 75, 500, '2025-03-03 20:15:00', 2600),
    (607, 75, 502, '2024-05-23 20:15:00', 6000),
    (610, 75, 503, '2025-06-24 20:15:00', 500),
    (605, 75, 506, '2025-10-02 20:15:00', 7500),
    (604, 76, 502, '2024-11-11 20:15:00', 3000);
