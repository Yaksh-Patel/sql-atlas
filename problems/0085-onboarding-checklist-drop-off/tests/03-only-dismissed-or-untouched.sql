-- name: Dismissed or untouched steps
-- checks: One step has only dismissals and another has no events at all; both still appear with 0. Filtering on action in WHERE, or joining with INNER JOIN, drops them; ignoring action counts the dismissals.
INSERT INTO onboarding_steps VALUES
    (1, 'Add a profile photo'),
    (2, 'Pick your hobbies'),
    (3, 'Join a community'),
    (4, 'Follow three members'),
    (5, 'Write your first post');
INSERT INTO checklist_events VALUES
    (1402001, 4201, 1, 'completed', '2025-06-02 10:00:00'),
    (1402002, 4201, 2, 'dismissed', '2025-06-02 10:01:00'),
    (1402003, 4201, 3, 'completed', '2025-06-02 10:04:00'),
    (1402004, 4202, 1, 'completed', '2025-06-03 18:20:00'),
    (1402005, 4202, 2, 'dismissed', '2025-06-03 18:20:40'),
    (1402006, 4203, 2, 'dismissed', '2025-06-04 07:00:00'),
    (1402007, 4203, 1, 'dismissed', '2025-06-04 07:00:10'),
    (1402008, 4203, 5, 'completed', '2025-06-05 12:00:00'),
    (1402009, 4204, 3, 'completed', '2025-06-05 15:30:00'),
    (1402010, 4204, 5, 'dismissed', '2025-06-05 15:31:00');
