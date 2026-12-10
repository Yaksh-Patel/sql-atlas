-- name: Retired steps
-- checks: Events for steps 7 and 9, which are no longer on the checklist, are left out; starting from the events rather than from onboarding_steps brings them back with a NULL name.
INSERT INTO onboarding_steps VALUES
    (1, 'Add a profile photo'),
    (2, 'Pick your hobbies'),
    (3, 'Join a community');
INSERT INTO checklist_events VALUES
    (1403001, 4301, 7, 'completed', '2024-02-10 09:00:00'),
    (1403002, 4301, 9, 'completed', '2024-02-10 09:05:00'),
    (1403003, 4301, 1, 'completed', '2024-02-10 09:06:00'),
    (1403004, 4302, 7, 'completed', '2024-03-01 20:00:00'),
    (1403005, 4302, 7, 'dismissed', '2024-03-01 20:00:30'),
    (1403006, 4302, 2, 'completed', '2024-03-01 20:02:00'),
    (1403007, 4303, 9, 'completed', '2024-03-15 11:11:00'),
    (1403008, 4303, 1, 'completed', '2024-03-15 11:12:00'),
    (1403009, 4303, 2, 'completed', '2024-03-15 11:14:00'),
    (1403010, 4304, 9, 'dismissed', '2024-04-02 08:00:00'),
    (1403011, 4304, 1, 'completed', '2024-04-02 08:01:00'),
    (1403012, 4304, 3, 'completed', '2024-04-03 22:45:00');
