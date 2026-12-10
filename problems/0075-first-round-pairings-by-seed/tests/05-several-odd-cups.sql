-- name: Several odd cups
-- checks: Each cup is drawn on its own: the last entrant of an odd cup gets a bye, not the top seed of the next cup.
INSERT INTO tournament_entries VALUES
    (503, 3431, 1, NULL),
    (503, 3432, 2, NULL),
    (503, 3433, 3, NULL),
    (503, 3434, 4, NULL),
    (501, 3411, 1, NULL),
    (501, 3412, 2, NULL),
    (501, 3413, 3, '2025-09-12 20:00:00'),
    (501, 3414, 4, NULL),
    (502, 3421, 1, '2025-09-11 16:30:00'),
    (502, 3422, 2, NULL),
    (502, 3423, 3, NULL),
    (502, 3424, 4, NULL),
    (502, 3425, 5, NULL),
    (502, 3426, 6, NULL);
