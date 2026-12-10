-- name: No events yet
-- checks: The checklist has just launched and checklist_events is empty: every step is still listed, each with 0.
INSERT INTO onboarding_steps VALUES
    (1, 'Add a profile photo'),
    (2, 'Pick your hobbies'),
    (3, 'Join a community'),
    (4, 'Follow three members');
