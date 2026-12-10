-- name: Completed again and again
-- checks: Members who redo a step many times (new photos, more communities) count once for it; counting events instead of members inflates every step.
INSERT INTO onboarding_steps VALUES
    (1, 'Add a profile photo'),
    (2, 'Pick your hobbies'),
    (3, 'Join a community'),
    (4, 'Follow three members');
INSERT INTO checklist_events VALUES
    (1401001, 4101, 1, 'completed', '2025-04-01 08:00:00'),
    (1401002, 4101, 1, 'completed', '2025-04-02 08:00:00'),
    (1401003, 4101, 1, 'completed', '2025-04-09 19:30:00'),
    (1401004, 4101, 1, 'completed', '2025-05-14 12:12:12'),
    (1401005, 4101, 3, 'completed', '2025-04-01 08:05:00'),
    (1401006, 4101, 3, 'completed', '2025-04-03 17:40:00'),
    (1401007, 4101, 3, 'completed', '2025-04-03 17:41:00'),
    (1401008, 4102, 1, 'completed', '2025-04-01 09:00:00'),
    (1401009, 4102, 2, 'completed', '2025-04-01 09:01:00'),
    (1401010, 4102, 2, 'completed', '2025-04-01 09:01:00'),
    (1401011, 4102, 3, 'completed', '2025-04-01 09:10:00'),
    (1401012, 4102, 4, 'completed', '2025-04-06 14:00:00'),
    (1401013, 4102, 4, 'completed', '2025-04-20 10:30:00'),
    (1401014, 4103, 3, 'completed', '2025-04-02 21:00:00'),
    (1401015, 4103, 3, 'completed', '2025-04-02 21:30:00'),
    (1401016, 4103, 3, 'completed', '2025-04-04 07:15:00');
