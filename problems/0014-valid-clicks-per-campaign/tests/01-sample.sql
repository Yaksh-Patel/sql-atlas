-- name: Sample
-- checks: The example from the statement.
INSERT INTO campaigns VALUES
    (1, 'Spring bulbs',         'search',  '2025-03-01'),
    (2, 'Herb kit launch',      'social',  '2025-03-10'),
    (3, 'Seed swap newsletter', 'email',   '2025-03-15'),
    (4, 'Houseplant care tips', 'video',   '2025-04-01'),
    (5, 'Patio pots sale',      'display', '2025-04-12'),
    (6, 'Spring bulbs',         'social',  '2025-04-20');

INSERT INTO clicks VALUES
    (10000, 1, '2025-03-01 08:12:44', false),
    (10001, 1, '2025-03-01 09:30:02', false),
    (10002, 2, '2025-03-10 12:00:19', true),
    (10003, 1, '2025-03-02 18:45:51', true),
    (10004, 2, '2025-03-10 12:05:37', false),
    (10005, 3, '2025-03-15 07:59:10', false),
    (10006, 2, '2025-03-11 21:14:03', false),
    (10007, 1, '2025-03-03 10:22:48', false),
    (10008, 4, '2025-04-01 16:40:25', false),
    (10009, 2, '2025-03-12 03:03:03', true),
    (10010, 4, '2025-04-02 11:11:56', true),
    (10011, 1, '2025-03-04 14:08:30', false),
    (10012, 2, '2025-03-13 19:27:14', false),
    (10013, 4, '2025-04-03 20:55:07', false),
    (10014, 6, '2025-04-20 09:01:42', false),
    (10015, 6, '2025-04-21 13:36:18', false);
