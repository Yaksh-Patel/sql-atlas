-- name: Four items, interleaved
-- checks: Lots and dispatches of four items are mixed together in time; each item has its own queue, so one item's lots never pay for another item's dispatches.
INSERT INTO stock_lots VALUES
    (361, 'PAL-EUR',  '2025-08-04 08:00:00',  30, 12.70),
    (362, 'WRAP-500', '2025-08-04 09:00:00',  20, 19.10),
    (363, 'TAPE-48',  '2025-08-04 10:00:00',  48,  2.40),
    (364, 'BOX-M',    '2025-08-05 08:00:00', 150,  0.87),
    (365, 'PAL-EUR',  '2025-08-06 08:00:00',  30, 12.95),
    (366, 'TAPE-48',  '2025-08-06 11:00:00',  48,  2.20),
    (367, 'WRAP-500', '2025-08-07 09:00:00',  20, 18.80);
INSERT INTO stock_dispatches VALUES
    (961, 'TAPE-48',  2, '2025-08-05 07:30:00',  30),
    (962, 'PAL-EUR',  4, '2025-08-05 07:40:00',  18),
    (963, 'WRAP-500', 1, '2025-08-05 07:50:00',   8),
    (964, 'BOX-M',    6, '2025-08-06 07:30:00', 120),
    (965, 'PAL-EUR',  8, '2025-08-07 07:40:00',  24),
    (966, 'TAPE-48',  3, '2025-08-07 07:30:00',  40),
    (967, 'WRAP-500', 5, '2025-08-08 07:50:00',  20),
    (968, 'BOX-M',    7, '2025-08-08 08:00:00',  30);
