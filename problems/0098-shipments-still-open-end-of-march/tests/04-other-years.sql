-- name: March in other years
-- checks: Shipments from March 2024 and March 2023 that are still open (held at a depot, stuck in transit, never scanned) are not part of the March 2025 review; open shipments from January and May 2025 aren't either.
INSERT INTO shipments VALUES
    (50021, 6, 'standard', '2023-03-15 10:20:00', 'held_at_depot'),
    (50402, 6, 'standard', '2024-03-05 09:00:00', 'in_transit'),
    (50418, 7, 'express',  '2024-03-31 21:40:00', NULL),
    (50433, 7, 'standard', '2024-03-12 13:30:00', 'delivered'),
    (51210, 8, 'standard', '2025-01-20 11:45:00', 'held_at_depot'),
    (51466, 1, 'standard', '2025-03-11 08:15:00', 'in_transit'),
    (51471, 2, 'next_day', '2025-03-19 16:00:00', 'delivered'),
    (51480, 2, 'standard', '2025-03-25 10:35:00', 'held_at_depot'),
    (51755, 3, 'express',  '2025-05-06 14:10:00', 'out_for_delivery');
