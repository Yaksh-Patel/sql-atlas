-- name: Edge of the 7-day window
-- checks: A click exactly 7 days before the order counts; one a second earlier, or earlier on the same calendar day, does not.
INSERT INTO clicks VALUES
    (10050, 1, 1040, '2025-06-08 12:00:00', false),
    (10051, 2, 1041, '2025-06-08 11:59:59', false),
    (10052, 3, 1042, '2025-06-08 09:00:00', false),
    (10053, 4, 1043, '2025-06-01 12:00:00', false),
    (10054, 2, 1043, '2025-06-08 12:00:00', false),
    (10055, 5, 1044, '2025-06-09 00:00:00', false);

INSERT INTO orders VALUES
    (80050, 1040, '2025-06-15 12:00:00',  95.00),
    (80051, 1041, '2025-06-15 12:00:00',  44.00),
    (80052, 1042, '2025-06-15 12:00:00',  18.75),
    (80053, 1043, '2025-06-15 12:00:00',  60.00),
    (80054, 1044, '2025-06-16 00:00:00',  27.30);
