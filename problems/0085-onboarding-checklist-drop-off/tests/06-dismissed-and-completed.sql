-- name: Dismissed and completed
-- checks: Members who dismissed a step and later completed it, or completed it and later dismissed it, count as completed, once; a member who only dismissed does not.
INSERT INTO onboarding_steps VALUES
    (1, 'Add a profile photo'),
    (2, 'Pick your hobbies'),
    (3, 'Join a community');
INSERT INTO checklist_events VALUES
    (1405001, 4501, 1, 'dismissed', '2025-08-04 09:00:00'),
    (1405002, 4501, 1, 'completed', '2025-08-11 19:30:00'),
    (1405003, 4502, 1, 'completed', '2025-08-04 10:00:00'),
    (1405004, 4502, 1, 'dismissed', '2025-08-05 10:00:00'),
    (1405005, 4503, 1, 'dismissed', '2025-08-04 12:00:00'),
    (1405006, 4503, 1, 'dismissed', '2025-08-06 12:00:00'),
    (1405007, 4501, 2, 'completed', '2025-08-11 19:31:00'),
    (1405008, 4502, 2, 'dismissed', '2025-08-05 10:01:00'),
    (1405009, 4503, 2, 'dismissed', '2025-08-06 12:01:00'),
    (1405010, 4503, 3, 'dismissed', '2025-08-06 12:02:00'),
    (1405011, 4503, 3, 'completed', '2025-08-20 16:45:00'),
    (1405012, 4503, 3, 'completed', '2025-08-21 16:45:00');
