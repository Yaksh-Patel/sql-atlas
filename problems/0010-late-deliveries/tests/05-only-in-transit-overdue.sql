-- name: Overdue shipments still in transit
-- checks: Shipments with no delivered_at are left out even when their promised date is long past; every delivered one is on time, so the answer is empty.
INSERT INTO shipments VALUES
    (50400, '2025-02-03', NULL),
    (50401, '2025-02-03', '2025-02-03 10:05:00'),
    (50402, '2025-02-04', NULL),
    (50403, '2025-02-04', '2025-02-02 17:30:00'),
    (50404, '2025-02-05', '2025-02-05 14:50:00'),
    (50405, '2025-01-20', NULL);
