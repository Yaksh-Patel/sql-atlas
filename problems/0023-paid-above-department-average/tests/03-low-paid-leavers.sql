-- name: Low-paid leavers
-- checks: Leavers on low salaries must not pull the average down and let extra people through.
INSERT INTO departments VALUES
    (30, 'Sales',      'Glasgow'),
    (50, 'Operations', 'Bristol');
INSERT INTO employees VALUES
    (1, 'Isla Dunmore',    30, 58000.00, NULL),
    (2, 'Teodor Varga',    30, 54000.00, NULL),
    (3, 'Wren Ashby',      30, 56500.00, NULL),
    (4, 'Cormac Doyle',    30, 31000.00, '2021-04-30'),
    (5, 'Yasmin Farouk',   50, 43000.00, NULL),
    (6, 'Benedikt Rauch',  50, 47750.00, NULL),
    (7, 'Lottie Gainsford',50, 29000.00, '2019-09-06'),
    (8, 'Emeka Nwosu',     50, 33500.00, '2020-12-18'),
    (9, 'Saoirse Keane',   NULL, 41000.00, NULL);
