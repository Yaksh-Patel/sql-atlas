-- name: Single-day absences
-- checks: Absences that start and end on the same day: a weekday counts 1, a Saturday, a Sunday or a holiday counts 0, and every one still gets a row.
INSERT INTO absences VALUES
    (1, 101, 'sick',   '2023-03-14', '2023-03-14'),
    (2, 102, 'annual', '2023-03-17', '2023-03-17'),
    (3, 103, 'sick',   '2023-03-18', '2023-03-18'),
    (4, 104, 'sick',   '2023-03-19', '2023-03-19'),
    (5, 101, 'annual', '2023-04-07', '2023-04-07'),
    (6, 105, 'unpaid', '2023-04-10', '2023-04-10'),
    (7, 106, 'annual', '2023-01-01', '2023-01-01'),
    (8, 102, 'annual', '2023-01-03', '2023-01-03');

INSERT INTO public_holidays VALUES
    ('2023-01-01', 'England and Wales', 'New Year''s Day'),
    ('2023-01-01', 'Scotland',          'New Year''s Day'),
    ('2023-01-02', 'England and Wales', 'New Year''s Day (substitute day)'),
    ('2023-01-02', 'Scotland',          '2nd January'),
    ('2023-01-03', 'Scotland',          'New Year''s Day (substitute day)'),
    ('2023-04-07', 'England and Wales', 'Good Friday'),
    ('2023-04-07', 'Scotland',          'Good Friday'),
    ('2023-04-10', 'England and Wales', 'Easter Monday');
