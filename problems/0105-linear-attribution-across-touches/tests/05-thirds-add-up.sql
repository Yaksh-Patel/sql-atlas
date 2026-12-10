-- name: Thirds add up
-- checks: Several orders with three touches each, all in the same channels, so each channel's thirds add up to whole orders; rounding every share first makes 0.99, and whole-number division makes 0.
INSERT INTO touches VALUES
    (900401, 1401, 'search', '2025-09-01 09:00:00'),
    (900402, 1401, 'email',  '2025-09-02 09:00:00'),
    (900403, 1401, 'social', '2025-09-03 09:00:00'),
    (900404, 1402, 'search', '2025-09-04 09:00:00'),
    (900405, 1402, 'email',  '2025-09-05 09:00:00'),
    (900406, 1402, 'social', '2025-09-06 09:00:00'),
    (900407, 1403, 'search', '2025-09-07 09:00:00'),
    (900408, 1403, 'email',  '2025-09-08 09:00:00'),
    (900409, 1403, 'social', '2025-09-09 09:00:00');

INSERT INTO orders VALUES
    (80401, 1401, '2025-09-10 10:00:00', 10.00),
    (80402, 1402, '2025-09-10 11:00:00', 10.00),
    (80403, 1403, '2025-09-10 12:00:00', 10.00);
