-- name: Everyone stayed
-- checks: Every viewer keeps the same main genre, some after sampling others: each genre has one row, from itself to itself.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (501, 'The Long Ferry', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (505, 'Paper Foxes', 'animation'),
    (506, 'Orbit Nine', 'sci_fi');

INSERT INTO plays VALUES
    (701, 81, 500, '2025-01-10 20:15:00', 3000),
    (708, 81, 501, '2025-04-10 20:15:00', 2800),
    (700, 82, 500, '2025-02-10 20:15:00', 3100),
    (710, 82, 503, '2025-02-12 20:15:00', 400),
    (705, 82, 500, '2025-05-10 20:15:00', 2000),
    (704, 82, 502, '2025-05-12 20:15:00', 1900),
    (706, 83, 504, '2025-03-10 20:15:00', 2700),
    (709, 83, 504, '2025-06-10 20:15:00', 2600),
    (707, 83, 506, '2025-06-11 20:15:00', 1000),
    (703, 84, 505, '2025-01-17 20:15:00', 1300),
    (702, 84, 505, '2025-04-17 20:15:00', 1250);
