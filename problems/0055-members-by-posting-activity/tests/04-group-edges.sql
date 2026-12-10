-- name: Group edges
-- checks: Members with exactly 0, 1, 2, 3 and 4 October posts: 2 is still light, 3 is already regular.
INSERT INTO users VALUES
    (4301, 'zero_zinnia',  'GB', '2024-01-01 09:00:00', 'active'),
    (4302, 'one_oak',      'GB', '2024-01-02 09:00:00', 'active'),
    (4303, 'two_tulips',   'FR', '2024-01-03 09:00:00', 'active'),
    (4304, 'three_thimbles', 'GB', '2024-01-04 09:00:00', 'active'),
    (4305, 'four_furrows', 'CA', '2024-01-05 09:00:00', 'active'),
    (4306, 'three_teacups', 'GB', '2024-01-06 09:00:00', 'active');

INSERT INTO posts VALUES
    (600301, 4302, 'text',  '2025-10-03 10:00:00', NULL),
    (600302, 4303, 'photo', '2025-10-04 11:00:00', NULL),
    (600303, 4303, 'photo', '2025-10-05 12:00:00', NULL),
    (600304, 4304, 'text',  '2025-10-06 13:00:00', NULL),
    (600305, 4304, 'link',  '2025-10-07 14:00:00', NULL),
    (600306, 4304, 'poll',  '2025-10-08 15:00:00', NULL),
    (600307, 4305, 'text',  '2025-10-09 16:00:00', NULL),
    (600308, 4305, 'text',  '2025-10-10 17:00:00', NULL),
    (600309, 4305, 'photo', '2025-10-11 18:00:00', NULL),
    (600310, 4305, 'photo', '2025-10-12 19:00:00', NULL),
    (600311, 4306, 'text',  '2025-10-13 20:00:00', NULL),
    (600312, 4306, 'text',  '2025-10-14 21:00:00', NULL),
    (600313, 4306, 'text',  '2025-10-15 22:00:00', NULL);
