-- name: Same department name in two offices
-- checks: Engineering in Leeds and Engineering in Glasgow are separate departments with separate blocks, in department_id order; one level appears in both, and unplaced staff sit at a level no department has.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Leeds'),
    (20, 'People',      'Leeds'),
    (50, 'Engineering', 'Glasgow');
INSERT INTO employees VALUES
    (61, 'Alfie Drummond',  50,   'L3', '2019-03-11', NULL),
    (62, 'Keira Lindgren',  50,   'L3', '2021-07-05', NULL),
    (63, 'Matteo Ricci',    50,   'L6', '2015-01-12', NULL),
    (64, 'Yusuf Demir',     10,   'L3', '2020-09-28', NULL),
    (65, 'Harriet Cole',    10,   'L2', '2023-01-16', NULL),
    (66, 'Ines Carvalho',   20,   'L4', '2018-02-19', NULL),
    (67, 'Zara Whitlock',   NULL, 'L5', '2025-08-04', NULL),
    (68, 'Brodie Fraser',   10,   'L2', '2022-05-23', '2024-11-29');
