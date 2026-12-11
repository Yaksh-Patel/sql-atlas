-- name: Edges of October
-- checks: A post at exactly 2025-10-01 00:00:00 and posts late on 31 October count; posts at 2025-09-30 23:59:59 and 2025-11-01 00:00:00 don't, and nor do posts from October 2024.
INSERT INTO users VALUES
    (4201, 'first_light',  'GB', '2024-02-02 08:00:00', 'active'),
    (4202, 'night_owl_nan', 'AU', '2024-05-17 23:10:44', 'active'),
    (4203, 'early_riser',  'US', '2023-09-09 05:55:55', 'active'),
    (4204, 'last_orders',  'GB', '2025-06-30 17:00:00', 'active');

INSERT INTO posts VALUES
    (600201, 4201, 'text',  '2025-10-01 00:00:00', NULL),
    (600202, 4201, 'photo', '2025-09-30 23:59:59', NULL),
    (600203, 4202, 'photo', '2025-10-31 18:05:12', NULL),
    (600204, 4202, 'text',  '2025-10-31 23:59:59', NULL),
    (600205, 4202, 'link',  '2025-10-15 12:00:00', NULL),
    (600206, 4203, 'text',  '2025-11-01 00:00:00', NULL),
    (600207, 4203, 'photo', '2025-10-31 07:20:31', NULL),
    (600208, 4204, 'poll',  '2025-11-01 00:00:00', NULL),
    (600209, 4203, 'text',  '2024-10-12 09:00:00', NULL),
    (600210, 4203, 'photo', '2024-10-20 18:30:00', NULL);
