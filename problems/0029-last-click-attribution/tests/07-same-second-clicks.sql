-- name: Clicks at the same second
-- checks: When two valid clicks share the latest time, the higher click_id wins and the order is credited to one campaign only.
INSERT INTO clicks VALUES
    (10075, 2, 1060, '2025-10-04 15:30:00', false),
    (10072, 4, 1060, '2025-10-04 15:30:00', false),
    (10070, 3, 1060, '2025-10-03 09:00:00', false),
    (10071, 1, 1061, '2025-10-05 08:00:00', false),
    (10078, 1, 1061, '2025-10-06 21:15:42', false),
    (10073, 5, 1061, '2025-10-06 21:15:42', false),
    (10074, 3, 1062, '2025-10-06 10:00:00', false),
    (10076, 3, 1062, '2025-10-06 10:00:00', false);

INSERT INTO orders VALUES
    (80070, 1060, '2025-10-04 16:00:00', 210.00),
    (80071, 1061, '2025-10-07 07:00:00',  48.00),
    (80072, 1062, '2025-10-06 10:05:00',  33.33);
