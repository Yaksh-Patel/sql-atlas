-- name: Mobile sessions across the season's edges
-- checks: A mobile session that starts at 23:50 on 30 September and ends in October is in the season and rules the player out; one that starts on 30 June and ends in July is not.
INSERT INTO players VALUES
    (3701, 'tarnfinch'),
    (3702, 'wickerjay');

INSERT INTO sessions VALUES
    (57001, 3701, 'pc',      '2025-08-05 19:00:00', '2025-08-05 20:15:00'),
    (57002, 3701, 'console', '2025-08-12 20:30:00', '2025-08-12 21:45:00'),
    (57003, 3701, 'mobile',  '2025-09-30 23:50:00', '2025-10-01 00:20:00'),
    (57004, 3702, 'pc',      '2025-07-09 18:10:00', '2025-07-09 19:30:00'),
    (57005, 3702, 'console', '2025-09-14 21:00:00', '2025-09-14 22:20:00'),
    (57006, 3702, 'mobile',  '2025-06-30 23:45:00', '2025-07-01 00:30:00');
