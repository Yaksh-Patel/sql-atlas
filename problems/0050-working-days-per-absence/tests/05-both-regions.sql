-- name: Holidays on both lists
-- checks: Weekday holidays that appear once for England and Wales and once for Scotland: each is one day off, never two.
INSERT INTO absences VALUES
    (1, 401, 'annual', '2025-04-14', '2025-04-25'),
    (2, 402, 'annual', '2025-05-01', '2025-05-09'),
    (3, 403, 'sick',   '2025-05-26', '2025-05-27'),
    (4, 404, 'annual', '2025-07-28', '2025-08-08'),
    (5, 405, 'annual', '2025-08-18', '2025-08-29'),
    (6, 401, 'sick',   '2025-06-02', '2025-06-03');

INSERT INTO public_holidays VALUES
    ('2025-04-18', 'England and Wales', 'Good Friday'),
    ('2025-04-18', 'Scotland',          'Good Friday'),
    ('2025-04-21', 'England and Wales', 'Easter Monday'),
    ('2025-05-05', 'England and Wales', 'Early May bank holiday'),
    ('2025-05-05', 'Scotland',          'Early May bank holiday'),
    ('2025-05-26', 'England and Wales', 'Spring bank holiday'),
    ('2025-05-26', 'Scotland',          'Spring bank holiday'),
    ('2025-08-04', 'Scotland',          'Summer bank holiday'),
    ('2025-08-25', 'England and Wales', 'Summer bank holiday');
