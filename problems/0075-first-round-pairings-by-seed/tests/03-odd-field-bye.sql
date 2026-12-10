-- name: An odd field gets a bye
-- checks: With an odd number of entrants left, the worst remaining seed gets a bye row with the highest match number and a NULL opponent; each match appears once.
INSERT INTO tournament_entries VALUES
    (302, 3215, 3, NULL),
    (302, 3211, 1, NULL),
    (302, 3218, 2, NULL),
    (301, 3204, 4, NULL),
    (301, 3201, 1, NULL),
    (301, 3206, 6, '2025-07-11 19:45:00'),
    (301, 3203, 3, NULL),
    (301, 3205, 5, NULL),
    (301, 3202, 2, NULL);
