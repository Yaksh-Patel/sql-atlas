-- name: A one-day period
-- checks: When first_day and last_day are the same day there are exactly three shift changes per ward, at 07:00, 15:00 and 23:00 of that day.
INSERT INTO wards VALUES
    (10, 'Larch'),
    (11, 'Rowan');
INSERT INTO stays VALUES
    (20501, 1501, 10, '2023-10-09 08:30:00', '2023-10-10 11:00:00'),
    (20502, 1504, 10, '2023-10-10 07:00:00', NULL),
    (20503, 1511, 11, '2023-10-10 16:00:00', '2023-10-11 09:30:00'),
    (20504, 1517, 11, '2023-10-10 12:15:00', '2023-10-10 23:00:00');
INSERT INTO report_period VALUES
    ('2023-10-10', '2023-10-10');
