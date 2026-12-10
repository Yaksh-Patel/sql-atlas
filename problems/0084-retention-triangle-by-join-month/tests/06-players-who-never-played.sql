-- name: Players who never played
-- checks: Players with no sessions (or only guest sessions from before joining) still count in their cohort's size, and a cohort in which nobody ever played still has a row, with 0.0 in its observable months.
INSERT INTO players VALUES
    (3501, 'umberfly',   '2025-07-04 11:00:00'),
    (3502, 'haloshard',  '2025-07-11 19:00:00'),
    (3503, 'rookvale',   '2025-07-19 09:30:00'),
    (3504, 'mirefen',    '2025-07-28 16:45:00'),
    (3505, 'pinewhistle','2025-08-02 12:00:00'),
    (3506, 'zestwing',   '2025-08-20 20:10:00'),
    (3507, 'cragmoor',   '2025-09-15 07:00:00');

INSERT INTO sessions VALUES
    (55004, 3501, '2025-07-04 11:20:00', '2025-07-04 12:00:00'),
    (55001, 3501, '2025-08-09 18:00:00', '2025-08-09 18:50:00'),
    (55006, 3501, '2025-10-02 20:00:00', '2025-10-02 20:30:00'),
    (55003, 3504, '2025-07-27 15:00:00', '2025-07-27 15:40:00'),
    (55005, 3506, '2025-08-20 20:15:00', '2025-08-20 21:00:00'),
    (55002, NULL, '2025-10-31 12:00:00', '2025-10-31 12:40:00');
