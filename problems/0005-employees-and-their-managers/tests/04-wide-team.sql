-- name: One manager, many reports
-- checks: A manager with six reports: each report appears once, and the manager appears once too.
INSERT INTO employees VALUES
    (1, 'Margot Delacroix', NULL, 'Chief Executive'),
    (2, 'Elias Brandt',     1,    'Head of Sales'),
    (3, 'Kemi Adeyemi',     2,    'Account Executive'),
    (4, 'Lorcan Duffy',     2,    'Account Executive'),
    (5, 'Sunita Pillai',    2,    'Account Executive'),
    (6, 'Viktor Hallberg',  2,    'Sales Engineer'),
    (7, 'Paloma Ruiz',      2,    'Sales Engineer'),
    (8, 'Dorian Fenwick',   2,    'Sales Coordinator');
