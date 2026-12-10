-- name: Two lots, two dispatches, same moment
-- checks: Two pallet lots at different prices arrive at the same moment (lower lot_id first) and two dispatches leave at the same moment (lower dispatch_id first); each still gets its own range of units.
INSERT INTO stock_lots VALUES
    (352, 'PAL-EUR', '2025-07-01 10:00:00', 20, 14.10),
    (351, 'PAL-EUR', '2025-07-01 10:00:00', 20, 12.90),
    (353, 'PAL-EUR', '2025-07-08 10:00:00', 20, 13.30);
INSERT INTO stock_dispatches VALUES
    (952, 'PAL-EUR', 3, '2025-07-02 07:30:00', 15),
    (951, 'PAL-EUR', 6, '2025-07-02 07:30:00', 15),
    (953, 'PAL-EUR', 2, '2025-07-09 07:30:00', 30);
