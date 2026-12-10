-- name: Sample
-- checks: The example from the statement: one open shipment has no status yet, one was picked up on the evening of 31 March, and open shipments from February and April stay out.
INSERT INTO shipments VALUES
    (50112, 1, 'standard', '2025-02-27 16:20:00', 'in_transit'),
    (50131, 2, 'express',  '2025-02-28 23:45:00', NULL),
    (50140, 1, 'next_day', '2025-03-01 07:05:00', 'delivered'),
    (50144, 3, 'standard', '2025-03-03 09:40:00', 'held_at_depot'),
    (50158, 2, 'standard', '2025-03-07 11:15:00', 'delivered'),
    (50161, 4, 'express',  '2025-03-12 14:30:00', 'in_transit'),
    (50167, 1, 'standard', '2025-03-18 10:00:00', 'delivered'),
    (50170, 5, 'next_day', '2025-03-24 16:50:00', 'out_for_delivery'),
    (50173, 6, 'standard', '2025-03-26 13:05:00', 'delivered'),
    (50183, 3, 'standard', '2025-03-28 08:25:00', 'delivered'),
    (50186, 4, 'standard', '2025-03-31 09:10:00', 'in_transit'),
    (50191, 2, 'express',  '2025-03-31 19:35:00', NULL),
    (50189, 1, 'standard', '2025-04-01 06:20:00', NULL),
    (50195, 5, 'standard', '2025-04-02 08:00:00', 'in_transit');
