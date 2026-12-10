-- name: The first and last moments of March
-- checks: A pickup at 00:00:00 on 1 March and pickups at midnight, one second past midnight and 23:59:59 on 31 March are in; 23:59:59 on 28 February and exactly 00:00:00 on 1 April are out.
INSERT INTO shipments VALUES
    (51001, 1, 'standard', '2025-02-28 23:59:59', 'in_transit'),
    (51002, 1, 'standard', '2025-03-01 00:00:00', 'in_transit'),
    (51003, 2, 'express',  '2025-03-31 00:00:00', 'held_at_depot'),
    (51004, 2, 'standard', '2025-03-31 00:00:01', 'in_transit'),
    (51005, 3, 'next_day', '2025-03-31 23:59:59', 'out_for_delivery'),
    (51006, 3, 'standard', '2025-04-01 00:00:00', 'in_transit'),
    (51007, 4, 'standard', '2025-04-01 00:00:00', NULL),
    (51008, 4, 'standard', '2025-03-31 12:00:00', 'delivered');
