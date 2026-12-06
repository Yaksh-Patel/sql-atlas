-- name: Christmas and New Year
-- checks: Absences across a year end where Christmas Day and New Year's Day fall on a Sunday and substitute days are listed too: the weekend holidays take nothing extra off.
INSERT INTO absences VALUES
    (1, 301, 'annual', '2022-12-23', '2023-01-03'),
    (2, 302, 'annual', '2022-12-19', '2022-12-30'),
    (3, 303, 'sick',   '2022-12-24', '2022-12-27'),
    (4, 304, 'annual', '2022-12-28', '2023-01-06'),
    (5, 305, 'annual', '2021-12-20', '2022-01-07');

INSERT INTO public_holidays VALUES
    ('2021-12-25', 'England and Wales', 'Christmas Day'),
    ('2021-12-26', 'England and Wales', 'Boxing Day'),
    ('2021-12-27', 'England and Wales', 'Christmas Day (substitute day)'),
    ('2021-12-28', 'England and Wales', 'Boxing Day (substitute day)'),
    ('2022-01-01', 'England and Wales', 'New Year''s Day'),
    ('2022-01-03', 'England and Wales', 'New Year''s Day (substitute day)'),
    ('2022-12-25', 'England and Wales', 'Christmas Day'),
    ('2022-12-26', 'England and Wales', 'Boxing Day'),
    ('2022-12-27', 'England and Wales', 'Christmas Day (substitute day)'),
    ('2023-01-01', 'England and Wales', 'New Year''s Day'),
    ('2023-01-02', 'England and Wales', 'New Year''s Day (substitute day)');
