-- name: Pickup order is not booking order
-- checks: Shipment ids run against the pickup times and rows are inserted shuffled; two shipments picked up at the same second come out by shipment_id. Rows are ordered by picked_up_at, then shipment_id.
INSERT INTO shipments VALUES
    (53009, 4, 'standard', '2025-03-06 10:00:00', 'in_transit'),
    (53017, 2, 'express',  '2025-03-21 15:30:00', NULL),
    (53002, 5, 'standard', '2025-03-30 08:45:00', 'held_at_depot'),
    (53014, 1, 'standard', '2025-03-13 12:10:00', 'out_for_delivery'),
    (53011, 3, 'standard', '2025-03-21 15:30:00', 'in_transit'),
    (53020, 8, 'next_day', '2025-03-02 07:20:00', 'in_transit'),
    (53005, 6, 'standard', '2025-03-13 11:55:00', 'delivered'),
    (53001, 7, 'standard', '2025-03-25 17:40:00', NULL);
