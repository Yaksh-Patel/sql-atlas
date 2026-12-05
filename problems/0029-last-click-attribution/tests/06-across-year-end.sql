-- name: Across the year end
-- checks: The window runs back across 31 December; clicks from weeks earlier are too old, even when they are the visitor's only clicks.
INSERT INTO clicks VALUES
    (10060, 3, 1050, '2025-12-20 10:00:00', false),
    (10061, 1, 1050, '2025-12-28 16:45:00', false),
    (10062, 4, 1051, '2025-12-02 09:30:00', false),
    (10063, 4, 1051, '2025-12-15 09:30:00', false),
    (10064, 2, 1052, '2025-12-31 23:59:59', false),
    (10065, 5, 1053, '2025-11-30 08:00:00', false);

INSERT INTO orders VALUES
    (80060, 1050, '2026-01-03 11:00:00', 150.00),
    (80061, 1051, '2026-01-02 09:30:00',  39.90),
    (80062, 1052, '2026-01-01 00:00:01',  21.00),
    (80063, 1053, '2026-01-05 14:00:00',  66.00);
