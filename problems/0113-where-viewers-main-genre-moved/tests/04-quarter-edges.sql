-- name: Quarter edges
-- checks: Plays in the last second of 2024 and at midnight on 1 July are out. Plays at midnight on 1 January, late on 31 March (one running on into April) and in the evening of 30 June are in, and one at midnight on 1 April belongs to the second quarter.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (505, 'Paper Foxes', 'animation'),
    (506, 'Orbit Nine', 'sci_fi');

INSERT INTO plays VALUES
    (302, 41, 500, '2024-12-31 23:59:59', 9000),
    (303, 41, 502, '2025-01-01 00:00:00', 1200),
    (311, 41, 502, '2025-06-30 20:30:00', 1500),
    (314, 42, 503, '2025-03-31 23:20:00', 5400),
    (301, 42, 500, '2025-04-01 00:00:00', 2000),
    (310, 43, 504, '2025-03-31 23:59:59.5', 2600),
    (304, 43, 505, '2025-04-10 20:15:00', 700),
    (306, 43, 504, '2025-06-30 23:59:59', 1800),
    (308, 44, 502, '2025-02-08 20:15:00', 3000),
    (312, 44, 506, '2025-07-01 00:00:00', 8000),
    (307, 45, 500, '2024-12-31 23:30:00', 5000),
    (300, 45, 503, '2025-05-05 20:15:00', 2400),
    (313, 46, 503, '2025-03-31 09:00:00', 3100),
    (305, 46, 502, '2025-02-02 20:15:00', 2500),
    (309, 46, 506, '2025-06-30 00:00:01', 1000);
