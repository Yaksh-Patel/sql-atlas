-- name: Many parcels still in transit
-- checks: Shipments promised for March but not yet delivered are in neither part of any rate; counting them drags both depots and the network down.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside');
INSERT INTO shipments VALUES
    (50300, 1, '2024-03-06', '2024-03-06 08:50:00'),
    (50301, 1, '2024-03-07', '2024-03-07 12:15:00'),
    (50302, 1, '2024-03-14', '2024-03-13 16:40:00'),
    (50303, 1, '2024-03-21', '2024-03-21 19:05:00'),
    (50304, 1, '2024-03-22', NULL),
    (50305, 1, '2024-03-26', NULL),
    (50306, 1, '2024-03-29', NULL),
    (50307, 2, '2024-03-08', '2024-03-08 10:10:00'),
    (50308, 2, '2024-03-15', '2024-03-18 09:30:00'),
    (50309, 2, '2024-03-28', NULL);
