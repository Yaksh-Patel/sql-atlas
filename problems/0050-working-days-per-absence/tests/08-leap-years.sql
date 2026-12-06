-- name: Leap years
-- checks: Absences across the end of February in leap and ordinary years: 29 February is counted when it is a weekday, and a Sunday inside the range is not.
INSERT INTO absences VALUES
    (1, 701, 'annual', '2024-02-28', '2024-03-01'),
    (2, 702, 'annual', '2023-02-28', '2023-03-01'),
    (3, 703, 'sick',   '2020-02-24', '2020-03-02'),
    (4, 704, 'annual', '2016-02-22', '2016-03-04');

INSERT INTO public_holidays VALUES
    ('2020-01-01', 'England and Wales', 'New Year''s Day'),
    ('2020-01-01', 'Scotland',          'New Year''s Day');
