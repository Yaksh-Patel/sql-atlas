-- name: Leavers in the tree
-- checks: Leavers reporting to current managers, and chains of leavers under leavers, are not counted and don't add levels; a current employee whose only reports have left is not a manager.
INSERT INTO employees VALUES
    (1, 'Harriet Osei',     NULL, NULL),
    (2, 'Lars Pettersen',   1,    NULL),
    (3, 'Amara Nwosu',      2,    NULL),
    (4, 'Quentin Hale',     3,    '2022-03-31'),
    (5, 'Rosa Ibarra',      4,    '2021-11-12'),
    (6, 'Kenji Mori',       5,    '2020-06-30'),
    (7, 'Freya Lockhart',   1,    NULL),
    (8, 'Dmitri Sokolov',   7,    '2024-12-20'),
    (9, 'Bethan Pryce',     1,    '2023-08-01');
