-- name: Cut-off on the last day of a month
-- checks: The latest session starts at 23:10 on 30 September, so September is observable even though no session starts in October; October is not.
INSERT INTO players VALUES
    (3701, 'quartzling', '2025-07-12 14:00:00'),
    (3702, 'hearthmoth', '2025-08-01 00:00:00'),
    (3703, 'skerrywind', '2025-09-30 08:00:00'),
    (3704, 'tallowmint', '2025-09-03 11:00:00');

INSERT INTO sessions VALUES
    (57003, 3701, '2025-07-12 14:30:00', '2025-07-12 15:00:00'),
    (57006, 3701, '2025-09-30 23:10:00', '2025-10-01 00:05:00'),
    (57001, 3702, '2025-08-01 00:00:00', '2025-08-01 00:40:00'),
    (57005, 3702, '2025-09-15 18:00:00', '2025-09-15 18:30:00'),
    (57002, 3703, '2025-09-30 08:30:00', '2025-09-30 09:00:00'),
    (57004, NULL, '2025-09-29 21:00:00', '2025-09-29 21:30:00');
