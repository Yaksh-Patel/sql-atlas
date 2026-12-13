-- name: Sample
-- checks: The example from the statement (campaign 3), a campaign that skips days now and then, a second campaign spending on some of the same days, and a campaign with a single day of spend.
INSERT INTO daily_spend VALUES
    (1, '2025-05-01', 120.00),
    (3, '2025-05-04', 300.00),
    (1, '2025-05-02',  95.50),
    (2, '2025-05-02',  45.00),
    (1, '2025-05-03', 140.00),
    (3, '2025-05-01', 200.00),
    (1, '2025-05-05', 110.00),
    (4, '2025-05-05', 310.00),
    (1, '2025-05-06',  60.25),
    (2, '2025-05-06',  52.40),
    (3, '2025-05-08', 100.00),
    (3, '2025-05-07', 150.00),
    (1, '2025-05-09', 130.00),
    (2, '2025-05-09',  38.00),
    (1, '2025-05-10',  75.00),
    (1, '2025-05-11',  90.00),
    (3, '2025-05-20',  80.00);
