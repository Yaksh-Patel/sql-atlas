-- name: One-day absences
-- checks: Single-day absences count one day each; two on consecutive days are one 2-day spell, the same day logged twice is one day, and a person whose only leave is one day gets 1, 1, 1.
INSERT INTO absences VALUES
    (501, 51, 'sick',   '2025-01-20', '2025-01-20'),
    (502, 51, 'sick',   '2025-01-21', '2025-01-21'),
    (503, 51, 'sick',   '2025-03-14', '2025-03-14'),
    (504, 51, 'sick',   '2025-03-14', '2025-03-14'),
    (505, 52, 'annual', '2025-12-31', '2025-12-31'),
    (506, 53, 'annual', '2025-05-02', '2025-05-02'),
    (507, 53, 'annual', '2025-05-06', '2025-05-06'),
    (508, 53, 'annual', '2025-05-08', '2025-05-08');
