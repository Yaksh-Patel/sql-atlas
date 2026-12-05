-- name: Long delays and parcels in transit together
-- checks: A delay of several weeks over two month ends is counted in full; in-transit shipments next to it stay out.
INSERT INTO shipments VALUES
    (50500, '2023-11-20', '2024-01-05 07:00:00'),
    (50501, '2023-11-20', NULL),
    (50502, '2023-12-01', '2023-12-03 09:30:00'),
    (50503, '2023-12-01', '2023-11-30 16:00:00'),
    (50504, '2023-12-02', NULL);
