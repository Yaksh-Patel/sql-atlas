-- name: A capped campaign
-- checks: A campaign that hits its 250.00 cap most days, so the same amount appears several times in one window: every day counts, even when amounts repeat.
INSERT INTO daily_spend VALUES
    (61, '2025-11-03', 250.00),
    (61, '2025-11-04', 250.00),
    (61, '2025-11-05', 250.00),
    (61, '2025-11-07', 180.40),
    (61, '2025-11-08', 250.00),
    (61, '2025-11-12', 250.00),
    (61, '2025-11-13', 250.00),
    (62, '2025-11-04', 250.00),
    (62, '2025-11-06', 250.00);
