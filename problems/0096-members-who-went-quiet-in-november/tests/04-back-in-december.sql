-- name: Back in December
-- checks: Members who skipped November and came back in December still went quiet in November; "nothing since October" leaves them out.
INSERT INTO users VALUES
    (4301, 'pressed_petals', 'active'),
    (4302, 'stitchcraft_ed', 'active'),
    (4303, 'sourdough_sam',  'active'),
    (4304, 'teasel_tom',     'active');
INSERT INTO posts VALUES
    (603001, 4301, '2025-10-04 10:00:00'),
    (603002, 4301, '2025-10-05 10:00:00'),
    (603003, 4301, '2025-12-02 10:00:00'),
    (603004, 4302, '2025-10-19 21:30:00'),
    (603005, 4302, '2025-12-24 08:00:00'),
    (603006, 4302, '2025-12-27 08:00:00'),
    (603007, 4303, '2025-10-11 06:00:00'),
    (603008, 4304, '2025-10-29 12:00:00'),
    (603009, 4304, '2025-11-15 12:00:00'),
    (603010, 4304, '2025-12-15 12:00:00');
