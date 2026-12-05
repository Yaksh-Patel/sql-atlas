-- name: Repeat buyers
-- checks: Each order is attributed on its own: one click can be credited with several orders, a newer click takes over, and a late order falls outside the window.
INSERT INTO clicks VALUES
    (10080, 1, 1070, '2025-04-01 09:00:00', false),
    (10081, 2, 1070, '2025-04-03 18:00:00', false),
    (10082, 3, 1071, '2025-04-02 12:00:00', false);

INSERT INTO orders VALUES
    (80080, 1070, '2025-04-02 10:00:00',  20.00),
    (80081, 1070, '2025-04-04 10:00:00',  35.50),
    (80082, 1070, '2025-04-09 10:00:00',  12.25),
    (80083, 1070, '2025-04-12 10:00:00',  80.00),
    (80084, 1071, '2025-04-02 12:30:00',  45.00),
    (80085, 1071, '2025-04-08 20:00:00',  45.00);
