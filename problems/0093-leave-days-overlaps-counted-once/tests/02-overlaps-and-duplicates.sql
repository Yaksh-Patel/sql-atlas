-- name: Overlaps and duplicates
-- checks: Chains of overlapping absences (A overlaps B, B overlaps C, A doesn't touch C), an absence nested inside another, the same absence entered twice and three absences on the same days all count each day once and make one spell.
INSERT INTO absences VALUES
    (101, 11, 'annual', '2025-02-03', '2025-02-10'),
    (102, 11, 'sick',   '2025-02-08', '2025-02-14'),
    (103, 11, 'annual', '2025-02-13', '2025-02-20'),
    (104, 12, 'parental', '2025-03-01', '2025-03-31'),
    (105, 12, 'sick',     '2025-03-10', '2025-03-12'),
    (106, 12, 'annual',   '2025-03-31', '2025-04-02'),
    (107, 13, 'annual', '2025-07-07', '2025-07-11'),
    (108, 13, 'annual', '2025-07-07', '2025-07-11'),
    (109, 13, 'annual', '2025-07-07', '2025-07-11'),
    (110, 13, 'sick',   '2025-11-03', '2025-11-04'),
    (111, 14, 'sick',   '2025-05-19', '2025-05-23'),
    (112, 14, 'unpaid', '2025-05-19', '2025-05-30'),
    (113, 14, 'annual', '2025-05-26', '2025-05-26');
