-- name: Clicks at the same second, before the start date and long after it
-- checks: Every valid click counts: two in the same second are two clicks, and a click's date relative to start_date doesn't matter.
INSERT INTO campaigns VALUES
    (1, 'Bare-root roses', 'search', '2025-02-10'),
    (2, 'Seed potatoes',   'email',  '2025-02-17'),
    (3, 'Cold frame kits', 'social', '2025-03-03');

INSERT INTO clicks VALUES
    (10000, 1, '2025-02-10 09:00:00', false),
    (10001, 1, '2025-02-10 09:00:00', false),
    (10002, 1, '2025-02-10 09:00:00', true),
    (10003, 2, '2025-02-16 18:30:00', false),
    (10004, 2, '2025-02-17 07:05:12', false),
    (10005, 3, '2025-03-04 10:10:10', false),
    (10006, 3, '2025-04-20 16:45:00', false);
