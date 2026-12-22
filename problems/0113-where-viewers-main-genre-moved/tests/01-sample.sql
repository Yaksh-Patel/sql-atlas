-- name: Sample
-- checks: Four viewers start on drama and take three different routes, one of them having watched it across two titles; one viewer has only a play of unknown length in the second quarter, and one starts watching in the second quarter.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (501, 'The Long Ferry', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (505, 'Paper Foxes', 'animation');

INSERT INTO plays VALUES
    (3, 1, 500, '2025-01-08 20:15:00', 3600),
    (11, 1, 502, '2025-01-19 18:40:00', 5400),
    (1, 1, 501, '2025-02-22 20:15:00', 2400),
    (15, 1, 500, '2025-04-12 21:05:00', 4000),
    (7, 2, 500, '2025-02-03 19:30:00', 5200),
    (6, 2, 502, '2025-05-02 20:15:00', 3000),
    (4, 2, 501, '2025-05-09 22:10:00', 1500),
    (9, 3, 501, '2025-03-14 20:45:00', 4800),
    (8, 4, 502, '2025-01-27 17:20:00', 2700),
    (12, 4, 503, '2025-02-11 20:15:00', 900),
    (16, 4, 503, '2025-06-06 21:30:00', 5000),
    (2, 5, 504, '2025-03-01 15:00:00', 3000),
    (13, 5, 504, '2025-04-20 15:10:00', NULL),
    (14, 6, 505, '2025-05-17 09:25:00', 2600),
    (10, 7, 500, '2025-03-22 21:50:00', 6100),
    (5, 7, 502, '2025-06-15 19:00:00', 1700);
