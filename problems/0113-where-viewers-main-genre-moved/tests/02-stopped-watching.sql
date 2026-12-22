-- name: Stopped watching
-- checks: Four viewers end up with no main genre in the second quarter: no plays at all, only a play of 0 seconds, only plays of unknown length, and nothing until July. All are counted under none.
INSERT INTO titles VALUES
    (500, 'Salt Harbour', 'drama'),
    (502, 'Second Breakfast', 'comedy'),
    (503, 'Cold Ledger', 'thriller'),
    (504, 'Moss and Stone', 'documentary'),
    (506, 'Orbit Nine', 'sci_fi');

INSERT INTO plays VALUES
    (101, 21, 500, '2025-01-15 20:15:00', 3000),
    (104, 22, 500, '2025-02-15 20:15:00', 2800),
    (109, 22, 502, '2025-05-03 20:15:00', 0),
    (100, 23, 503, '2025-03-05 20:15:00', 4100),
    (103, 23, 500, '2025-04-07 20:15:00', NULL),
    (108, 23, 503, '2025-06-08 20:15:00', NULL),
    (105, 24, 503, '2025-02-26 20:15:00', 3900),
    (106, 24, 502, '2025-07-04 20:15:00', 5000),
    (111, 25, 500, '2025-01-30 20:15:00', 3300),
    (110, 25, 500, '2025-05-30 20:15:00', 3500),
    (107, 26, 506, '2025-03-19 20:15:00', 2500),
    (102, 26, 504, '2025-04-28 20:15:00', 2500);
