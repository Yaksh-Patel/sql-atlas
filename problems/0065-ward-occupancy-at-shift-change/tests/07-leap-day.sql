-- name: Across a leap day
-- checks: The shift changes run through 29 February and stop at 23:00 on the last day (1 March): nine per ward, none missing at either end.
INSERT INTO wards VALUES
    (12, 'Hazel'),
    (13, 'Alder');
INSERT INTO stays VALUES
    (20601, 1602, 12, '2024-02-27 15:30:00', '2024-02-29 15:00:00'),
    (20602, 1608, 12, '2024-02-29 07:00:00', '2024-03-02 09:00:00'),
    (20603, 1615, 12, '2024-03-01 18:20:00', NULL),
    (20604, 1622, 13, '2024-02-28 22:00:00', '2024-03-01 07:00:00'),
    (20605, 1629, 13, '2024-03-01 23:00:00', '2024-03-03 10:00:00');
INSERT INTO report_period VALUES
    ('2024-02-28', '2024-03-01');
