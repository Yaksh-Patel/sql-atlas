-- name: Ties, inserted shuffled
-- checks: Several people share the same number of leave days (one of them only after overlaps are counted once); rows come out by leave_days descending, then employee_id, whatever order the absences were inserted in.
INSERT INTO absences VALUES
    (615, 65, 'annual', '2025-07-14', '2025-07-18'),
    (603, 61, 'sick',   '2025-02-10', '2025-02-14'),
    (611, 64, 'annual', '2025-10-01', '2025-10-03'),
    (601, 62, 'annual', '2025-09-08', '2025-09-12'),
    (612, 64, 'annual', '2025-10-02', '2025-10-05'),
    (608, 63, 'unpaid', '2025-04-01', '2025-04-10'),
    (602, 62, 'annual', '2025-11-17', '2025-11-21'),
    (614, 65, 'sick',   '2025-07-16', '2025-07-25'),
    (604, 61, 'annual', '2025-08-04', '2025-08-08'),
    (613, 64, 'sick',   '2025-12-01', '2025-12-06'),
    (616, 66, 'annual', '2025-03-24', '2025-03-28');
