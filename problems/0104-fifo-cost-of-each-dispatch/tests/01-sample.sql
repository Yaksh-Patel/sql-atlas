-- name: Sample
-- checks: The example from the statement: dispatch 906 of 60 pallets draws on three lots (30 + 25 + 5 units); 903 uses up the last of lot 301 exactly; 905 runs from one roll of stretch wrap lot into the next; tape that was never dispatched has no row.
INSERT INTO stock_lots VALUES
    (301, 'PAL-EUR',  '2025-01-06 08:30:00', 40, 12.50),
    (302, 'WRAP-500', '2025-01-08 10:15:00', 24, 18.90),
    (303, 'PAL-EUR',  '2025-01-20 09:00:00', 30, 13.10),
    (304, 'PAL-EUR',  '2025-02-03 08:45:00', 25, 12.80),
    (305, 'WRAP-500', '2025-02-05 11:20:00', 24, 19.75),
    (306, 'PAL-EUR',  '2025-02-17 09:10:00', 50, 13.40),
    (307, 'TAPE-48',  '2025-02-18 14:00:00', 60,  2.35);
INSERT INTO stock_dispatches VALUES
    (901, 'PAL-EUR',  3, '2025-01-10 07:40:00', 25),
    (902, 'WRAP-500', 1, '2025-01-14 07:30:00', 10),
    (903, 'PAL-EUR',  5, '2025-01-15 07:45:00', 15),
    (904, 'WRAP-500', 6, '2025-01-29 07:30:00', 10),
    (905, 'WRAP-500', 2, '2025-02-12 07:35:00', 10),
    (906, 'PAL-EUR',  1, '2025-02-20 07:50:00', 60),
    (907, 'PAL-EUR',  4, '2025-02-25 07:40:00', 20);
