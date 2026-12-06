-- name: A few slow visitors
-- checks: Most visitors move on within minutes but two take days: the median stays small, an average would not.
INSERT INTO site_events VALUES
    (1,  1070, 'ad_click', '2025-04-07 09:00:00'),
    (2,  1070, 'signup',   '2025-04-07 09:03:00'),
    (3,  1070, 'purchase', '2025-04-07 09:23:00'),
    (4,  1071, 'ad_click', '2025-04-07 10:00:00'),
    (5,  1071, 'signup',   '2025-04-07 10:04:00'),
    (6,  1071, 'purchase', '2025-04-07 10:22:00'),
    (7,  1072, 'ad_click', '2025-04-07 11:00:00'),
    (8,  1072, 'signup',   '2025-04-07 11:06:00'),
    (9,  1073, 'ad_click', '2025-04-07 12:00:00'),
    (10, 1073, 'signup',   '2025-04-07 12:07:00'),
    (11, 1074, 'ad_click', '2025-04-07 13:00:00'),
    (12, 1075, 'ad_click', '2025-04-08 09:00:00'),
    (13, 1075, 'signup',   '2025-04-08 09:09:00'),
    (14, 1074, 'signup',   '2025-04-13 19:00:00'),
    (15, 1074, 'purchase', '2025-04-14 08:00:00'),
    (16, 1075, 'purchase', '2025-04-14 23:00:00');
