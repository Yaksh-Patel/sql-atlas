-- name: Over the new year
-- checks: A period from 31 December to 1 January: the shift changes cross the year boundary, and the last day's three handovers are included.
INSERT INTO wards VALUES
    (14, 'Birch'),
    (15, 'Cedar');
INSERT INTO stays VALUES
    (20701, 1703, 14, '2024-12-30 11:00:00', '2025-01-01 07:00:00'),
    (20702, 1710, 14, '2024-12-31 23:00:00', '2025-01-02 08:30:00'),
    (20703, 1716, 14, '2025-01-01 13:45:00', NULL),
    (20704, 1721, 15, '2025-01-01 20:00:00', '2025-01-02 10:00:00');
INSERT INTO report_period VALUES
    ('2024-12-31', '2025-01-01');
