-- name: The only unplaced person has left
-- checks: A leaver who was never placed in a department leaves no Unassigned block behind; leavers count nowhere, and a department whose staff have all left has no rows.
INSERT INTO departments VALUES
    (10, 'Design',     'Leeds'),
    (20, 'Operations', 'Glasgow'),
    (30, 'Finance',    'Bristol');
INSERT INTO employees VALUES
    (41, 'Rosa Delacroix', 10,   'L2', '2021-01-11', NULL),
    (42, 'Ewan McTavish',  10,   'L2', '2022-06-20', NULL),
    (43, 'Ingrid Solberg', 10,   'L4', '2015-10-05', NULL),
    (44, 'Marcus Oyelaran', 20,  'L1', '2024-02-26', NULL),
    (45, 'Fenella Grey',   20,   'L3', '2019-08-19', NULL),
    (46, 'Hamza Qureshi',  20,   'L3', '2020-11-30', '2025-03-31'),
    (47, 'Tilly Brookes',  30,   'L5', '2016-04-04', '2024-10-31'),
    (48, 'Nils Ekdahl',    NULL, 'L1', '2025-02-03', '2025-02-28');
