-- name: Holidays on a weekend
-- checks: St Andrew's Day on a Saturday and on a Sunday, each with a Monday substitute: the weekend date is already a day off and must not be taken off again.
INSERT INTO absences VALUES
    (1, 501, 'annual', '2024-11-25', '2024-12-06'),
    (2, 502, 'annual', '2024-11-29', '2024-12-01'),
    (3, 503, 'annual', '2025-11-24', '2025-12-05'),
    (4, 504, 'sick',   '2025-11-27', '2025-12-02');

INSERT INTO public_holidays VALUES
    ('2024-11-30', 'Scotland', 'St Andrew''s Day'),
    ('2024-12-02', 'Scotland', 'St Andrew''s Day (substitute day)'),
    ('2025-11-30', 'Scotland', 'St Andrew''s Day'),
    ('2025-12-01', 'Scotland', 'St Andrew''s Day (substitute day)');
