-- name: One left, or nobody
-- checks: A cup with a single entrant left has just a bye; a cup where everyone withdrew has no rows; two entrants with a gap of three seeds between them still play each other.
INSERT INTO tournament_entries VALUES
    (601, 3501, 1, '2025-10-03 11:00:00'),
    (601, 3502, 2, NULL),
    (602, 3511, 1, '2025-10-02 09:00:00'),
    (602, 3512, 2, '2025-10-02 09:30:00'),
    (602, 3513, 3, '2025-10-03 14:20:00'),
    (603, 3521, 1, NULL),
    (603, 3522, 2, '2025-10-01 18:00:00'),
    (603, 3523, 3, '2025-10-02 18:00:00'),
    (603, 3524, 4, '2025-10-03 18:00:00'),
    (603, 3525, 5, NULL),
    (604, 3531, 1, NULL);
