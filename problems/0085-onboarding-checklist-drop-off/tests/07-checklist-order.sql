-- name: Checklist order
-- checks: Steps are stored out of order and their names sort differently from step_no; the rows must come back in checklist order (ORDER BY step_no), and an untouched step in the middle keeps its place with 0.
INSERT INTO onboarding_steps VALUES
    (6, 'Add your town'),
    (2, 'Write your first post'),
    (5, 'Choose a cover image'),
    (1, 'Verify your email'),
    (4, 'Like three posts'),
    (3, 'Browse the hobby map');
INSERT INTO checklist_events VALUES
    (1406001, 4601, 1, 'completed', '2023-11-20 08:00:00'),
    (1406002, 4601, 2, 'completed', '2023-11-20 08:15:00'),
    (1406003, 4601, 4, 'completed', '2023-11-21 09:00:00'),
    (1406004, 4601, 5, 'completed', '2023-11-22 10:00:00'),
    (1406005, 4602, 1, 'completed', '2023-11-20 12:00:00'),
    (1406006, 4602, 2, 'completed', '2023-11-20 12:30:00'),
    (1406007, 4602, 6, 'completed', '2023-11-23 18:00:00'),
    (1406008, 4603, 1, 'completed', '2023-11-21 07:00:00'),
    (1406009, 4603, 4, 'completed', '2023-11-21 07:20:00'),
    (1406010, 4604, 1, 'completed', '2023-11-22 22:00:00'),
    (1406011, 4604, 3, 'dismissed', '2023-11-22 22:01:00');
