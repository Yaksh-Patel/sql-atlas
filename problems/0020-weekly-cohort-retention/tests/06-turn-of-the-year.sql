-- name: Turn of the year
-- checks: Cohorts in the last weeks of December: week 1 can fall in the next calendar year, and the week of 30 December 2024 starts in 2024.
INSERT INTO users VALUES
    (61, '2024-12-26 11:00:00'),
    (62, '2024-12-24 09:30:00'),
    (63, '2024-12-31 16:00:00'),
    (64, '2025-01-02 10:00:00'),
    (65, '2024-12-18 14:00:00');
INSERT INTO events VALUES
    (601, 61, 'app_open',    '2025-01-02 10:15:00'),
    (602, 62, 'note_create', '2024-12-27 12:00:00'),
    (603, 63, 'note_edit',   '2025-01-07 08:00:00'),
    (604, 65, 'search',      '2024-12-24 20:00:00');
