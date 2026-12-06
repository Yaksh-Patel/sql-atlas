-- name: No holidays listed
-- checks: The holiday table is empty, so only weekends come off; several absences start or end on a Sunday.
INSERT INTO absences VALUES
    (1, 201, 'annual', '2019-06-09', '2019-06-16'),
    (2, 202, 'sick',   '2019-06-12', '2019-06-17'),
    (3, 203, 'annual', '2019-06-01', '2019-06-30'),
    (4, 204, 'sick',   '2019-07-06', '2019-07-07'),
    (5, 201, 'annual', '2019-07-21', '2019-07-26'),
    (6, 205, 'unpaid', '2019-08-05', '2019-08-09');
