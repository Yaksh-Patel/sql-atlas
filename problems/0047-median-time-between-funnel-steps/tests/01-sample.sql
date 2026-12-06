-- name: Sample
-- checks: The example from the statement: a repeated click, a purchase outside the 7 days, a visitor who signed up before clicking, and a purchase without a signup.
INSERT INTO site_events VALUES
    (1,  1005, 'signup',    '2025-05-03 11:00:00'),
    (2,  1005, 'purchase',  '2025-05-03 11:40:00'),
    (3,  1001, 'ad_click',  '2025-05-05 09:00:00'),
    (4,  1001, 'page_view', '2025-05-05 09:02:00'),
    (5,  1001, 'signup',    '2025-05-05 09:25:00'),
    (6,  1002, 'ad_click',  '2025-05-05 10:00:00'),
    (7,  1001, 'purchase',  '2025-05-05 10:10:00'),
    (8,  1002, 'ad_click',  '2025-05-06 08:00:00'),
    (9,  1002, 'signup',    '2025-05-06 08:30:00'),
    (10, 1003, 'ad_click',  '2025-05-06 14:00:00'),
    (11, 1003, 'signup',    '2025-05-06 14:12:00'),
    (12, 1003, 'purchase',  '2025-05-06 15:00:00'),
    (13, 1004, 'ad_click',  '2025-05-07 09:00:00'),
    (14, 1005, 'ad_click',  '2025-05-07 20:00:00'),
    (15, 1006, 'ad_click',  '2025-05-08 07:00:00'),
    (16, 1006, 'purchase',  '2025-05-08 07:30:00'),
    (17, 1002, 'purchase',  '2025-05-08 12:00:00'),
    (18, 1004, 'signup',    '2025-05-09 18:00:00'),
    (19, 1004, 'purchase',  '2025-05-15 08:00:00');
