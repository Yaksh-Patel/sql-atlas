-- name: Channels that never spent
-- checks: Display has campaigns but no spend at all, and video last spent in April: both still have a row with 0 on every day.
INSERT INTO campaigns VALUES
    (11, 'Seed swap', 'display'),
    (12, 'Greenhouse tour', 'video'),
    (13, 'Tulip sale', 'search'),
    (14, 'Compost guide', 'display'),
    (15, 'Pond plants', 'social');

INSERT INTO daily_spend VALUES
    (12, '2025-04-14', 420.00),
    (13, '2025-05-28', 75.50),
    (13, '2025-06-01', 82.00),
    (13, '2025-06-02', 61.25),
    (13, '2025-06-04', 90.00),
    (13, '2025-06-07', 55.00),
    (13, '2025-06-10', 70.00),
    (15, '2025-05-30', 33.00),
    (15, '2025-06-03', 48.00),
    (15, '2025-06-09', 52.40);
