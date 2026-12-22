-- name: Ids out of order
-- checks: Imported records: older visits have higher ids than newer ones, which would swap first visits, returns and regular visits.
INSERT INTO appointments VALUES
    (6590, 1601, 105, 'completed', '2024-01-16 09:00:00'),
    (6501, 1601, 105, 'completed', '2025-01-28 09:00:00'),
    (6580, 1602, 106, 'completed', '2024-12-03 09:00:00'),
    (6540, 1602, 106, 'completed', '2025-01-29 09:00:00'),
    (6510, 1602, 106, 'completed', '2025-02-26 09:00:00'),
    (6570, 1603, 100, 'completed', '2025-01-30 09:00:00'),
    (6520, 1603, 100, 'completed', '2025-02-27 09:00:00');
