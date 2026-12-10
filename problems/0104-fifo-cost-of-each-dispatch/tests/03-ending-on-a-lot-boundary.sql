-- name: Ending exactly on a lot boundary
-- checks: Dispatches that use up a lot exactly, or are exactly one lot, take nothing from the next lot: it touches the dispatch's range at the edge but shares no unit, so it isn't counted in lots_used.
INSERT INTO stock_lots VALUES
    (331, 'LBL-ROLL', '2025-05-01 09:00:00', 12, 4.10),
    (332, 'LBL-ROLL', '2025-05-01 14:00:00', 12, 4.25),
    (333, 'LBL-ROLL', '2025-05-02 10:00:00',  6, 4.40),
    (335, 'PAL-EUR',  '2025-05-01 08:00:00', 20, 13.00),
    (336, 'PAL-EUR',  '2025-05-05 08:00:00', 20, 13.20);
INSERT INTO stock_dispatches VALUES
    (931, 'LBL-ROLL', 1, '2025-05-02 08:00:00', 12),
    (932, 'LBL-ROLL', 2, '2025-05-02 09:00:00',  4),
    (933, 'LBL-ROLL', 3, '2025-05-03 08:00:00',  8),
    (934, 'LBL-ROLL', 4, '2025-05-04 08:00:00',  6),
    (935, 'PAL-EUR',  6, '2025-05-06 07:30:00', 20),
    (936, 'PAL-EUR',  7, '2025-05-07 07:30:00', 20);
