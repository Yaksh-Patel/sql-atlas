-- name: Long leave swallows short
-- checks: A long absence keeps its spell open past shorter absences that start and end inside it, including one with the same start date; a piece starting after a short one has ended still belongs to the long one's spell.
INSERT INTO absences VALUES
    (401, 41, 'parental', '2025-01-13', '2025-04-11'),
    (402, 41, 'sick',     '2025-02-03', '2025-02-05'),
    (403, 41, 'annual',   '2025-03-17', '2025-03-21'),
    (404, 41, 'annual',   '2025-04-07', '2025-04-25'),
    (405, 42, 'annual',   '2025-06-02', '2025-06-03'),
    (406, 42, 'unpaid',   '2025-06-02', '2025-06-27'),
    (407, 42, 'sick',     '2025-06-16', '2025-06-17'),
    (408, 43, 'sick',     '2025-08-04', '2025-08-29'),
    (409, 43, 'annual',   '2025-08-11', '2025-08-11'),
    (410, 43, 'annual',   '2025-08-20', '2025-08-22'),
    (411, 43, 'annual',   '2025-08-30', '2025-09-05');
