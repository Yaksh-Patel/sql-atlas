-- name: Gaps of 27, 28 and 29 days
-- checks: Users back 27 or 28 days after their last event never leave; back after 29 days, they are out for exactly one day; back after 30, for two.
INSERT INTO events VALUES
    (2201, 21, 'note_edit', 'web', '2025-04-14 10:00:00'),
    (2208, 21, 'search', 'web', '2025-05-11 10:00:00'),
    (2206, 22, 'note_edit', 'ios', '2025-04-14 10:00:00'),
    (2204, 22, 'search', 'ios', '2025-05-12 10:00:00'),
    (2202, 23, 'note_edit', 'android', '2025-04-14 10:00:00'),
    (2209, 23, 'search', 'android', '2025-05-13 10:00:00'),
    (2207, 24, 'note_edit', 'web', '2025-04-14 10:00:00'),
    (2205, 24, 'search', 'web', '2025-05-14 10:00:00'),
    (2203, 25, 'note_edit', 'ios', '2025-04-20 08:00:00');
