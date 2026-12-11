-- name: March of other years
-- checks: Promises for March 2023 and March 2025 are not March 2024, whenever they were delivered.
INSERT INTO depots VALUES
    (2, 'Harbourside'),
    (6, 'Ashby Cross');
INSERT INTO shipments VALUES
    (51000, 2, '2024-03-04', '2024-03-04 10:00:00'),
    (51001, 2, '2024-03-11', '2024-03-10 16:30:00'),
    (51002, 2, '2024-03-18', '2024-03-20 09:15:00'),
    (51003, 2, '2025-03-05', '2025-03-07 11:00:00'),
    (51004, 6, '2023-03-14', '2023-03-14 13:40:00'),
    (51005, 6, '2023-03-21', '2023-03-21 08:05:00'),
    (51006, 6, '2025-03-10', '2025-03-10 17:20:00');
