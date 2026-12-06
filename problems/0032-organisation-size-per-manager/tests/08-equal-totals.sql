-- name: Equal totals
-- checks: Several managers with the same total, inserted in reverse order: ties are broken by employee_id ascending.
INSERT INTO employees VALUES
    (60, 'Zainab Oyelaran',  40,   NULL),
    (59, 'Yannick Roux',     40,   NULL),
    (58, 'Xanthe Moss',      30,   NULL),
    (57, 'Wilbur Tran',      56,   NULL),
    (56, 'Verity Coles',     20,   NULL),
    (55, 'Ulrich Bauer',     10,   NULL),
    (54, 'Thea Lindgren',    10,   NULL),
    (53, 'Sami Virtanen',    30,   '2024-06-30'),
    (52, 'Rhiannon Bell',    30,   NULL),
    (40, 'Quincy Adair',     50,   NULL),
    (30, 'Petra Novak',      50,   NULL),
    (20, 'Oscar Ilori',      50,   NULL),
    (10, 'Nadia Farrow',     50,   NULL),
    (50, 'Magnus Ellingsen', NULL, NULL);
