-- name: Sample
-- checks: The example from the statement: weekends, holidays listed for both regions, a holiday on a Saturday, a single day, and absences with no working days at all.
INSERT INTO absences VALUES
    (1,  12, 'annual',   '2023-12-21', '2024-01-03'),
    (2,  12, 'sick',     '2024-02-12', '2024-02-12'),
    (3,  31, 'annual',   '2024-03-25', '2024-04-05'),
    (4,   7, 'sick',     '2024-05-04', '2024-05-07'),
    (5,  45, 'sick',     '2024-06-08', '2024-06-09'),
    (6,   7, 'annual',   '2024-11-25', '2024-12-06'),
    (7,  31, 'unpaid',   '2024-02-26', '2024-03-01'),
    (8,  19, 'parental', '2024-07-01', '2024-08-23'),
    (9,  45, 'annual',   '2024-09-15', '2024-09-22'),
    (10, 52, 'sick',     '2024-04-01', '2024-04-01');

INSERT INTO public_holidays VALUES
    ('2023-12-25', 'England and Wales', 'Christmas Day'),
    ('2023-12-25', 'Scotland',          'Christmas Day'),
    ('2023-12-26', 'England and Wales', 'Boxing Day'),
    ('2023-12-26', 'Scotland',          'Boxing Day'),
    ('2024-01-01', 'England and Wales', 'New Year''s Day'),
    ('2024-01-01', 'Scotland',          'New Year''s Day'),
    ('2024-01-02', 'Scotland',          '2nd January'),
    ('2024-03-29', 'England and Wales', 'Good Friday'),
    ('2024-03-29', 'Scotland',          'Good Friday'),
    ('2024-04-01', 'England and Wales', 'Easter Monday'),
    ('2024-05-06', 'England and Wales', 'Early May bank holiday'),
    ('2024-05-06', 'Scotland',          'Early May bank holiday'),
    ('2024-11-30', 'Scotland',          'St Andrew''s Day'),
    ('2024-12-02', 'Scotland',          'St Andrew''s Day (substitute day)');
