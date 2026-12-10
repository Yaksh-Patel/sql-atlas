-- name: Back to back
-- checks: Leave that starts the day after other leave ends joins the same spell, also across a month end and in a chain of three; a weekend or a single day not on leave between two absences keeps them apart.
INSERT INTO absences VALUES
    (201, 21, 'annual', '2025-04-28', '2025-04-30'),
    (202, 21, 'sick',   '2025-05-01', '2025-05-02'),
    (203, 21, 'unpaid', '2025-05-03', '2025-05-04'),
    (204, 22, 'annual', '2025-06-02', '2025-06-06'),
    (205, 22, 'annual', '2025-06-09', '2025-06-13'),
    (206, 22, 'sick',   '2025-09-15', '2025-09-16'),
    (207, 22, 'sick',   '2025-09-18', '2025-09-19'),
    (208, 23, 'annual', '2025-10-06', '2025-10-10'),
    (209, 23, 'sick',   '2025-10-11', '2025-10-11'),
    (210, 23, 'annual', '2025-10-13', '2025-10-17'),
    (211, 24, 'annual', '2025-02-24', '2025-02-28'),
    (212, 24, 'annual', '2025-03-01', '2025-03-02');
