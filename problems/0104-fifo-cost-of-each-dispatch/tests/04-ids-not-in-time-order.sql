-- name: Ids keyed in late
-- checks: Lot and dispatch ids run against time (a lot keyed in late has a lower id than the lots after it, and so does a dispatch); FIFO follows received_at and dispatched_at, not the ids.
INSERT INTO stock_lots VALUES
    (349, 'WRAP-500', '2025-06-02 10:00:00', 10, 18.50),
    (341, 'WRAP-500', '2025-06-09 10:00:00', 10, 19.40),
    (345, 'WRAP-500', '2025-06-16 10:00:00', 10, 20.10),
    (342, 'TAPE-48',  '2025-06-01 11:00:00', 30,  2.30),
    (340, 'TAPE-48',  '2025-06-05 11:00:00', 30,  2.45);
INSERT INTO stock_dispatches VALUES
    (948, 'WRAP-500', 2, '2025-06-10 07:30:00', 12),
    (941, 'WRAP-500', 5, '2025-06-17 07:30:00', 12),
    (944, 'WRAP-500', 8, '2025-06-18 07:30:00',  6),
    (947, 'TAPE-48',  1, '2025-06-03 07:40:00', 10),
    (943, 'TAPE-48',  4, '2025-06-06 07:40:00', 40);
