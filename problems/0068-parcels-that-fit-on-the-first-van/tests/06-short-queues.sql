-- name: Short queues
-- checks: A depot with one parcel and depots whose whole queue fits load everything; each depot's van starts empty, even though the three queues together weigh more than 150 kg.
INSERT INTO loading_queue VALUES
    (700801, 4, '2025-03-21 05:30:00', 18.60),
    (700811, 7, '2025-03-21 05:02:00', 22.00),
    (700812, 7, '2025-03-21 05:06:30', 30.00),
    (700813, 7, '2025-03-21 05:11:45', 28.00),
    (700821, 8, '2025-03-21 05:01:10', 30.00),
    (700822, 8, '2025-03-21 05:04:20', 30.00),
    (700823, 8, '2025-03-21 05:08:50', 25.00);
