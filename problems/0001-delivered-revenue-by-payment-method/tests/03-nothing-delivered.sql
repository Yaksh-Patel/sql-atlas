-- name: Nothing delivered yet
-- checks: With no delivered orders the answer is empty, not a row of zeros.
INSERT INTO orders VALUES
    (1000, 1, 'pending',   'card',      25.00, '2025-01-02 10:00:00'),
    (1001, 2, 'shipped',   'paypal',    18.75, '2025-01-02 11:30:00'),
    (1002, 3, 'cancelled', NULL,        60.00, '2025-01-03 09:15:00'),
    (1003, 4, 'returned',  'gift_card', 42.00, '2025-01-04 16:40:00');
