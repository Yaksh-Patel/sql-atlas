-- name: Window starts at the first click
-- checks: The 7 days run from the first click, not from the signup: a purchase 3 days after a late signup can still fall outside them.
INSERT INTO site_events VALUES
    (1, 1050, 'ad_click', '2025-10-01 09:00:00'),
    (2, 1051, 'ad_click', '2025-10-02 10:00:00'),
    (3, 1051, 'signup',   '2025-10-02 10:15:00'),
    (4, 1052, 'ad_click', '2025-10-03 08:00:00'),
    (5, 1051, 'purchase', '2025-10-03 10:15:00'),
    (6, 1050, 'signup',   '2025-10-06 09:00:00'),
    (7, 1052, 'signup',   '2025-10-08 08:00:00'),
    (8, 1050, 'purchase', '2025-10-09 09:00:00'),
    (9, 1052, 'purchase', '2025-10-10 08:00:00');
