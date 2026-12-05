-- name: Every campaign has real clicks
-- checks: Bot clicks are left out of the count even when every campaign has some valid clicks.
INSERT INTO campaigns VALUES
    (1, 'Raised bed kits',     'search', '2025-05-05'),
    (2, 'Tomato seedlings',    'social', '2025-05-12'),
    (3, 'Watering can bundle', 'email',  '2025-05-19');

INSERT INTO clicks VALUES
    (10000, 1, '2025-05-05 08:00:05', false),
    (10001, 1, '2025-05-05 08:00:06', true),
    (10002, 1, '2025-05-06 12:30:40', false),
    (10003, 2, '2025-05-12 17:45:00', false),
    (10004, 2, '2025-05-12 17:45:01', true),
    (10005, 2, '2025-05-12 17:45:02', true),
    (10006, 3, '2025-05-19 09:15:27', false),
    (10007, 3, '2025-05-20 22:48:33', false),
    (10008, 3, '2025-05-21 06:02:14', false);
