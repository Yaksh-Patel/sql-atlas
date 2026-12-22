-- name: An empty base
-- checks: Every user has gone by the middle of May and nobody is active in May at all: every day still has its row, with 0 once the base is empty.
INSERT INTO events VALUES
    (2501, 51, 'note_edit', 'web', '2025-04-06 10:00:00'),
    (2503, 52, 'note_share', 'ios', '2025-04-10 10:00:00'),
    (2505, 52, 'note_edit', 'ios', '2025-04-11 10:00:00'),
    (2502, 53, 'note_share', 'android', '2025-04-18 10:00:00'),
    (2504, 54, 'note_create', 'web', '2025-03-01 10:00:00');
