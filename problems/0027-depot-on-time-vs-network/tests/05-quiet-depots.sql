-- name: Depots with nothing delivered for March
-- checks: Depots with only in-transit parcels, only February or April promises, or no shipments at all are left out; with one depot left, its rate is the network rate and the gap is 0.0.
INSERT INTO depots VALUES
    (4, 'Millbrook'),
    (5, 'Castle Quay'),
    (6, 'Ashby Cross'),
    (8, 'Old Mill Lane');
INSERT INTO shipments VALUES
    (50400, 4, '2024-03-12', NULL),
    (50401, 4, '2024-03-25', NULL),
    (50402, 5, '2024-02-27', '2024-02-27 14:00:00'),
    (50403, 5, '2024-04-03', '2024-04-02 11:20:00'),
    (50404, 6, '2024-03-05', '2024-03-05 09:00:00'),
    (50405, 6, '2024-03-13', '2024-03-12 13:35:00'),
    (50406, 6, '2024-03-20', '2024-03-22 10:50:00');
