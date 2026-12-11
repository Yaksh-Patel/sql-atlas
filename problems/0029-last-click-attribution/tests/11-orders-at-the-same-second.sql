-- name: Orders at the same second
-- checks: Each order is attributed on its own, even when two orders share a visitor and a second, or are both without a visitor at the same second.
INSERT INTO clicks VALUES
    (10100, 2, 1090, '2025-11-03 09:00:00', false),
    (10101, 4, 1091, '2025-11-03 12:00:00', false);

INSERT INTO orders VALUES
    (80100, 1090, '2025-11-03 10:00:00', 30.00),
    (80101, 1090, '2025-11-03 10:00:00', 45.00),
    (80102, NULL, '2025-11-03 11:15:00', 20.00),
    (80103, NULL, '2025-11-03 11:15:00', 12.50),
    (80104, 1091, '2025-11-03 12:30:00', 60.00);
