-- name: Bot clicks
-- checks: Bot clicks never get credit, even when they are the latest click or share the latest second; a visitor with only bot clicks is unattributed.
INSERT INTO clicks VALUES
    (10040, 2, 1030, '2025-09-01 10:00:00', false),
    (10041, 3, 1030, '2025-09-02 10:00:00', false),
    (10042, 5, 1030, '2025-09-03 09:00:00', true),
    (10043, 4, 1031, '2025-09-02 12:00:00', true),
    (10044, 4, 1031, '2025-09-02 12:00:05', true),
    (10045, 1, 1032, '2025-09-01 18:30:00', false),
    (10046, 1, 1032, '2025-09-02 18:30:00', false),
    (10047, 5, 1032, '2025-09-02 18:30:00', true);

INSERT INTO orders VALUES
    (80040, 1030, '2025-09-03 09:10:00',  73.00),
    (80041, 1031, '2025-09-02 12:30:00',  56.60),
    (80042, 1032, '2025-09-02 19:00:00',  12.00);
