-- name: Who counts as a member
-- checks: Deactivated accounts and anyone who joined at or after 2025-11-01 00:00:00 are left out, posts or not; someone who joined late on 31 October is a member with 0 posts.
INSERT INTO users VALUES
    (4501, 'gone_gardening', 'GB', '2023-04-01 10:00:00', 'deactivated'),
    (4502, 'just_in_time',   'GB', '2025-10-31 23:30:00', 'active'),
    (4503, 'new_in_town',    'NZ', '2025-11-01 00:00:00', 'active'),
    (4504, 'old_hand',       'GB', '2023-02-14 11:11:11', 'active'),
    (4505, 'paused_potter',  'CA', '2024-07-07 07:07:07', 'deactivated'),
    (4506, 'november_knits', 'IE', '2025-11-20 18:00:00', 'active');

INSERT INTO posts VALUES
    (600501, 4501, 'photo', '2025-10-04 09:00:00', NULL),
    (600502, 4501, 'photo', '2025-10-05 09:00:00', NULL),
    (600503, 4504, 'text',  '2025-10-09 20:20:20', NULL),
    (600504, 4505, 'text',  '2025-10-18 14:00:00', NULL),
    (600505, 4505, 'link',  '2025-10-19 14:00:00', NULL),
    (600506, 4505, 'photo', '2025-10-20 14:00:00', NULL),
    (600507, 4506, 'photo', '2025-11-21 08:15:00', NULL);
