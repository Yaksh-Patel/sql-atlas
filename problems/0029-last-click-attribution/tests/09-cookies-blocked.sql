-- name: Nothing attributed
-- checks: Orders with a NULL visitor_id and orders whose visitor never clicked are all unattributed; the result is a single NULL row.
INSERT INTO clicks VALUES
    (10090, 1, 1080, '2025-08-01 10:00:00', false),
    (10091, 2, 1081, '2025-08-02 11:00:00', false),
    (10092, 3, 1082, '2025-08-03 12:00:00', true);

INSERT INTO orders VALUES
    (80090, NULL, '2025-08-01 10:05:00',  59.00),
    (80091, NULL, '2025-08-02 11:30:00',  24.50),
    (80092, 1083, '2025-08-03 09:00:00', 102.75),
    (80093, 1082, '2025-08-03 12:10:00',  14.00);
