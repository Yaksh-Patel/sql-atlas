-- name: Empty wards and quiet shifts
-- checks: Every ward gets a row at every shift change: a ward with no stays at all and a ward that is empty at some handovers show 0, not 1 and not a missing row.
INSERT INTO wards VALUES
    (17, 'Hawthorn'),
    (18, 'Juniper'),
    (19, 'Maple'),
    (20, 'Willow');
INSERT INTO stays VALUES
    (20301, 1301, 17, '2024-11-04 09:30:00', '2024-11-04 20:15:00'),
    (20302, 1306, 17, '2024-11-05 12:00:00', '2024-11-05 18:45:00'),
    (20303, 1312, 18, '2024-11-03 21:30:00', '2024-11-05 10:00:00'),
    (20304, 1319, 18, '2024-11-04 08:15:00', '2024-11-04 13:30:00'),
    (20305, 1324, 19, '2024-11-05 22:10:00', NULL);
INSERT INTO report_period VALUES
    ('2024-11-04', '2024-11-05');
