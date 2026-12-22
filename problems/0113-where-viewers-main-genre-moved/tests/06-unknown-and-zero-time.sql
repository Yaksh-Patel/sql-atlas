-- name: Unknown and zero watch time
-- checks: A genre with only unknown watch times never beats a genre that was really watched, in either quarter. Viewers whose first-quarter plays all have 0 or unknown seconds have no main genre there and are left out, whatever they watched later.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (505, 'Paper Foxes', 'animation'),
    (506, 'Orbit Nine', 'sci_fi');

INSERT INTO plays VALUES
    (513, 61, 506, '2025-01-07 20:15:00', NULL),
    (512, 61, 506, '2025-01-08 20:15:00', NULL),
    (515, 61, 500, '2025-01-09 20:15:00', 600),
    (505, 61, 505, '2025-04-07 20:15:00', NULL),
    (500, 61, 502, '2025-04-09 20:15:00', 450),
    (511, 62, 503, '2025-02-07 20:15:00', 0),
    (502, 62, 503, '2025-05-07 20:15:00', 3600),
    (501, 63, 504, '2025-03-07 20:15:00', NULL),
    (503, 63, 504, '2025-06-07 20:15:00', 2700),
    (506, 64, 502, '2025-02-17 20:15:00', NULL),
    (510, 64, 502, '2025-02-18 20:15:00', 1300),
    (504, 64, 504, '2025-02-19 20:15:00', 1100),
    (507, 64, 502, '2025-05-19 20:15:00', 900),
    (509, 64, 503, '2025-05-21 20:15:00', 0),
    (508, 65, 500, '2025-01-25 20:15:00', 0),
    (514, 65, 502, '2025-01-26 20:15:00', NULL);
