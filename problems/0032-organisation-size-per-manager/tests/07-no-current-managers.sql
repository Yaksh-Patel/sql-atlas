-- name: Nobody manages anyone now
-- checks: Every remaining report has left, so there are no managers and no rows, even though current employees still appear as manager_id on leavers' rows.
INSERT INTO employees VALUES
    (1, 'Seraphina Wolde', NULL, NULL),
    (2, 'Thaddeus Grieve', NULL, NULL),
    (3, 'Uma Krishnan',    1,    '2022-05-31'),
    (4, 'Vaughan Ellery',  3,    '2021-09-30'),
    (5, 'Wilhelmina Batt', 2,    '2025-03-14'),
    (6, 'Xavier Lund',     NULL, NULL);
