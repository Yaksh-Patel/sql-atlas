-- name: Nothing open in March
-- checks: Every March 2025 shipment has been delivered, so the answer is empty, even though open shipments from other months (and from March 2024) are in the table.
INSERT INTO shipments VALUES
    (52001, 1, 'standard', '2025-02-20 15:00:00', 'in_transit'),
    (52002, 2, 'standard', '2025-03-04 09:30:00', 'delivered'),
    (52003, 3, 'express',  '2025-03-17 12:45:00', 'delivered'),
    (52004, 4, 'next_day', '2025-03-31 20:10:00', 'delivered'),
    (52005, 5, 'standard', '2025-04-01 08:05:00', NULL),
    (52006, 6, 'standard', '2024-03-22 11:20:00', 'held_at_depot'),
    (52007, 7, 'standard', '2025-04-14 10:00:00', 'out_for_delivery');
