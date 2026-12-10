-- name: Nobody placed yet
-- checks: A new office whose current staff are all still unplaced: the result is the Unassigned block and the grand total, which have the same headcount but different labels.
INSERT INTO departments VALUES
    (10, 'Engineering', 'Remote');
INSERT INTO employees VALUES
    (101, 'Hana Okafor',    NULL, 'L2', '2025-10-06', NULL),
    (102, 'Tomasz Webb',    NULL, 'L2', '2025-10-06', NULL),
    (103, 'Priya Lennox',   NULL, 'L4', '2025-10-13', NULL),
    (104, 'Callum Brandt',  10,   'L3', '2019-02-11', '2025-09-30');
