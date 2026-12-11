-- name: Same day, different times
-- checks: Two lots arrive on the same day hours apart and the later one has the lower lot_id; two dispatches leave on the same day and the later one has the lower dispatch_id. The order is by the full timestamp; ids only break ties at the same moment.
INSERT INTO stock_lots VALUES
    (386, 'WRAP-500', '2025-10-06 08:00:00', 10, 18.00),
    (381, 'WRAP-500', '2025-10-06 15:00:00', 10, 20.00),
    (388, 'WRAP-500', '2025-10-13 09:00:00', 10, 19.00);
INSERT INTO stock_dispatches VALUES
    (987, 'WRAP-500', 2, '2025-10-07 07:30:00',  6),
    (982, 'WRAP-500', 5, '2025-10-07 16:00:00',  8),
    (989, 'WRAP-500', 4, '2025-10-14 07:30:00', 10);
