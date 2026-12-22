-- name: Nobody before or during May
-- checks: The only events are from last year and from June: 31 rows of zeros.
INSERT INTO events VALUES
    (2901, 91, 'note_edit', 'ios', '2024-05-02 10:00:00'),
    (2904, 91, 'search', 'ios', '2024-05-20 10:00:00'),
    (2903, 92, 'note_edit', 'android', '2025-06-01 08:00:00'),
    (2902, 93, 'note_share', 'web', '2025-06-15 08:00:00');
