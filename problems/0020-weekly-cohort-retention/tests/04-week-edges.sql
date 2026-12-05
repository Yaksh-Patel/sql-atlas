-- name: Week edges
-- checks: Sunday 23:59:59 belongs to the earlier week; week 1 starts at 00:00 on Monday cohort_week + 7 and stops before 00:00 on cohort_week + 14.
INSERT INTO users VALUES
    (41, '2024-03-03 23:59:59'),
    (42, '2024-03-04 00:00:00'),
    (43, '2024-03-06 10:00:00'),
    (44, '2024-03-07 12:00:00');
INSERT INTO events VALUES
    (401, 41, 'app_open',    '2024-03-05 09:00:00'),
    (402, 42, 'app_open',    '2024-03-11 00:00:00'),
    (403, 43, 'note_edit',   '2024-03-17 23:59:59'),
    (404, 44, 'note_create', '2024-03-10 23:59:59'),
    (405, 44, 'app_open',    '2024-03-18 00:00:00');
