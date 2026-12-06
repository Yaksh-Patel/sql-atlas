-- name: Long absences
-- checks: Absences of weeks and months running across a year end and through a winter of holidays, one ending on a holiday.
INSERT INTO absences VALUES
    (1, 801, 'parental', '2023-10-02', '2024-03-29'),
    (2, 802, 'sick',     '2023-11-20', '2024-01-12'),
    (3, 803, 'annual',   '2023-12-27', '2024-01-02'),
    (4, 804, 'unpaid',   '2023-11-27', '2023-12-08');

INSERT INTO public_holidays VALUES
    ('2023-11-30', 'Scotland',          'St Andrew''s Day'),
    ('2023-12-25', 'England and Wales', 'Christmas Day'),
    ('2023-12-25', 'Scotland',          'Christmas Day'),
    ('2023-12-26', 'England and Wales', 'Boxing Day'),
    ('2023-12-26', 'Scotland',          'Boxing Day'),
    ('2024-01-01', 'England and Wales', 'New Year''s Day'),
    ('2024-01-01', 'Scotland',          'New Year''s Day'),
    ('2024-01-02', 'Scotland',          '2nd January'),
    ('2024-03-29', 'England and Wales', 'Good Friday'),
    ('2024-03-29', 'Scotland',          'Good Friday'),
    ('2024-04-01', 'England and Wales', 'Easter Monday');
