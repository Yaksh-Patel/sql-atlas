-- name: Pence just under an edge
-- checks: Amounts with 50p or more just below an edge (24.50, 74.60, 199.50 and so on) belong to the lower band; rounding the amount to whole pounds first pushes them into the band above.
INSERT INTO orders VALUES
    (1201, 51,  24.50, '2025-09-03 08:12:00'),
    (1202, 52,  74.60, '2025-09-03 17:40:00'),
    (1203, 53,  99.75, '2025-09-04 12:01:00'),
    (1204, 54, 124.95, '2025-09-05 19:33:00'),
    (1205, 55, 199.50, '2025-09-06 10:20:00'),
    (1206, 56,   2.50, '2025-09-06 11:45:00'),
    (1207, 57,  60.20, '2025-09-07 09:09:00'),
    (1208, 58, 174.99, '2025-09-08 14:52:00'),
    (1209, 59,  49.51, '2025-09-09 16:18:00');
