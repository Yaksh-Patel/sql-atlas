-- name: A single reporting chain
-- checks: Everyone manages exactly one person: the name must be the person above, not the person below or the employee themself.
INSERT INTO employees VALUES
    (1, 'Gideon Marsh',    NULL, 'Chief Executive'),
    (2, 'Pilar Esteban',   1,    'Chief Operating Officer'),
    (3, 'Rhys Llewellyn',  2,    'Head of Operations'),
    (4, 'Annika Holm',     3,    'Operations Manager'),
    (5, 'Jude Okoro',      4,    'Operations Analyst');
