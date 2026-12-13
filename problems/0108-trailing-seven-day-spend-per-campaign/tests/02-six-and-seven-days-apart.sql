-- name: Six and seven days apart
-- checks: The window's far edge: a spend exactly six days earlier is inside the seven days, one exactly seven days earlier is not.
INSERT INTO daily_spend VALUES
    (11, '2025-06-02', 100.00),
    (11, '2025-06-08',  40.00),
    (11, '2025-06-15',  25.00),
    (12, '2025-06-02',  70.00),
    (12, '2025-06-09',  55.00),
    (12, '2025-06-15',  30.00),
    (12, '2025-06-16',  12.50),
    (13, '2025-06-20', 210.00),
    (13, '2025-06-26',  65.00),
    (13, '2025-06-27',  18.00);
