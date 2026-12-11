-- name: A day with nobody in the unit
-- checks: The middle day of the period has no patients, admissions or discharges on any ward, and still gets its three shift changes per ward, all 0.
INSERT INTO wards VALUES
    (10, 'Larch'),
    (11, 'Rowan');
INSERT INTO stays VALUES
    (21001, 1901, 10, '2025-04-06 14:00:00', '2025-04-07 16:30:00'),
    (21002, 1902, 11, '2025-04-07 09:15:00', '2025-04-07 20:00:00'),
    (21003, 1903, 10, '2025-04-09 08:00:00', NULL),
    (21004, 1904, 11, '2025-04-09 13:45:00', '2025-04-10 10:00:00');
INSERT INTO report_period VALUES
    ('2025-04-07', '2025-04-09');
