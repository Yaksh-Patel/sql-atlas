-- name: Two no-email records at the same moment
-- checks: Records with no email are separate patients even when they were registered at the same time.
INSERT INTO patients VALUES
    (1000, 4, NULL,                    '2025-02-03 09:00:00'),
    (1001, 4, NULL,                    '2025-02-03 09:00:00'),
    (1002, 4, 'noor.aziz@example.com', '2025-02-03 09:00:00'),
    (1003, 5, NULL,                    '2025-02-03 09:00:00');
