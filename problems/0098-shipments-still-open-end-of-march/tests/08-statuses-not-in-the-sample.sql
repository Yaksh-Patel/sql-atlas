-- name: Statuses not in the sample
-- checks: A shipment is open unless its status is delivered, whatever the status says: customs_hold and awaiting_collection are open too.
INSERT INTO shipments VALUES
    (50801, 6, 'express',  '2025-03-11 09:20:00', 'customs_hold'),
    (50802, 6, 'standard', '2025-03-12 15:45:00', 'delivered'),
    (50803, 2, 'standard', '2025-03-19 08:05:00', 'awaiting_collection'),
    (50804, 2, 'next_day', '2025-03-21 17:30:00', 'in_transit'),
    (50805, 4, 'standard', '2025-04-02 10:00:00', 'customs_hold');
