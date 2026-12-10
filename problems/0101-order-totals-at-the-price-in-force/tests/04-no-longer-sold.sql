-- name: A product no longer sold
-- checks: One product was withdrawn at the end of June and has no current price; its earlier orders are still priced from its history. Another product's only price is still current.
INSERT INTO price_history VALUES
    (150, 12.00, '2024-05-01 00:00:00', '2025-02-01 00:00:00'),
    (150, 13.50, '2025-02-01 00:00:00', '2025-06-30 00:00:00'),
    (151, 30.00, '2024-01-01 00:00:00', NULL);
INSERT INTO orders VALUES
    (4001, 51, '2025-01-20 11:00:00'),
    (4002, 52, '2025-02-01 00:00:00'),
    (4003, 53, '2025-06-29 23:59:59'),
    (4004, 51, '2025-07-14 15:30:00'),
    (4005, 54, '2024-12-24 09:40:00');
INSERT INTO order_items VALUES
    (4001, 150, 2), (4001, 151, 1),
    (4002, 150, 1),
    (4003, 150, 4), (4003, 151, 2),
    (4004, 151, 1),
    (4005, 150, 3);
