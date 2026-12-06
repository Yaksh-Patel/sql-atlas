-- name: Nothing to count
-- checks: Absences made up only of weekend days and holidays (an Easter weekend, a Christmas break) have 0 working days and must still be returned.
INSERT INTO absences VALUES
    (1, 601, 'sick',   '2024-03-29', '2024-04-01'),
    (2, 602, 'sick',   '2024-06-22', '2024-06-23'),
    (3, 603, 'annual', '2024-12-25', '2024-12-26'),
    (4, 604, 'annual', '2024-12-23', '2024-12-27'),
    (5, 605, 'unpaid', '2024-08-24', '2024-08-26');

INSERT INTO public_holidays VALUES
    ('2024-03-29', 'England and Wales', 'Good Friday'),
    ('2024-03-29', 'Scotland',          'Good Friday'),
    ('2024-04-01', 'England and Wales', 'Easter Monday'),
    ('2024-08-26', 'England and Wales', 'Summer bank holiday'),
    ('2024-12-25', 'England and Wales', 'Christmas Day'),
    ('2024-12-25', 'Scotland',          'Christmas Day'),
    ('2024-12-26', 'England and Wales', 'Boxing Day'),
    ('2024-12-26', 'Scotland',          'Boxing Day');
