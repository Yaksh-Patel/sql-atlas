-- name: One person
-- checks: A single current employee gives three rows: their level, their department's All levels row and the grand total, each with headcount 1; CUBE would add a fourth.
INSERT INTO departments VALUES
    (30, 'Finance', 'Remote');
INSERT INTO employees VALUES
    (71, 'Greta Lindqvist', 30, 'L4', '2018-06-11', NULL),
    (72, 'Owen Castell',    30, 'L2', '2021-03-01', '2022-09-30');
