-- name: History before the report
-- checks: Patients last seen in 2023, last winter, and the week before the report; one new patient. A later visit in the report looks back at the earlier one inside it.
INSERT INTO appointments VALUES
    (6104, 1201, 104, 'completed', '2023-05-09 10:00:00'),
    (6122, 1201, 104, 'completed', '2025-01-14 10:00:00'),
    (6131, 1201, 104, 'completed', '2025-02-13 10:00:00'),
    (6101, 1202, 105, 'completed', '2024-02-20 15:00:00'),
    (6119, 1202, 105, 'completed', '2025-01-14 15:00:00'),
    (6134, 1203, 106, 'completed', '2025-01-03 09:00:00'),
    (6113, 1203, 106, 'completed', '2025-01-14 09:00:00'),
    (6116, 1204, 100, 'completed', '2025-01-14 11:00:00'),
    (6107, 1204, 100, 'completed', '2025-03-11 11:00:00'),
    (6125, 1205, 101, 'completed', '2023-01-10 08:00:00'),
    (6128, 1205, 101, 'completed', '2024-12-30 08:00:00'),
    (6110, 1205, 101, 'completed', '2025-01-15 08:00:00');
