-- name: Several people with no manager recorded
-- checks: Each person with no manager is the top of a separate tree; their organisations are counted separately, and one with no reports doesn't appear.
INSERT INTO employees VALUES
    (1,  'Genevieve Starling', NULL, NULL),
    (2,  'Hamza Qureshi',      1,    NULL),
    (3,  'Elodie Marchetti',   2,    NULL),
    (4,  'Bastian Kroll',      2,    NULL),
    (5,  'Nia Llewellyn',      NULL, NULL),
    (6,  'Cormac Duffy',       5,    NULL),
    (7,  'Priyanka Rao',       6,    NULL),
    (8,  'Tariq Mensah',       7,    NULL),
    (9,  'Ottilie Shaw',       NULL, NULL),
    (10, 'Mateus Pinto',       NULL, '2024-02-29'),
    (11, 'Yara Haddad',        10,   '2024-01-15');
