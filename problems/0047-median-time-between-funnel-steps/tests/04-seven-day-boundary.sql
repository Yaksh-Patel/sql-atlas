-- name: Edge of the 7 days
-- checks: A signup or purchase exactly 7 days after the first click counts; one minute later does not.
INSERT INTO site_events VALUES
    (1,  1030, 'ad_click', '2025-08-01 10:00:00'),
    (2,  1031, 'ad_click', '2025-08-01 11:00:00'),
    (3,  1032, 'ad_click', '2025-08-02 09:00:00'),
    (4,  1033, 'ad_click', '2025-08-02 09:30:00'),
    (5,  1033, 'signup',   '2025-08-02 10:00:00'),
    (6,  1034, 'ad_click', '2025-08-03 00:00:00'),
    (7,  1034, 'signup',   '2025-08-03 12:00:00'),
    (8,  1032, 'signup',   '2025-08-04 09:00:00'),
    (9,  1030, 'signup',   '2025-08-08 10:00:00'),
    (10, 1031, 'signup',   '2025-08-08 11:01:00'),
    (11, 1031, 'purchase', '2025-08-08 11:30:00'),
    (12, 1032, 'purchase', '2025-08-09 09:00:00'),
    (13, 1033, 'purchase', '2025-08-09 09:31:00'),
    (14, 1034, 'purchase', '2025-08-10 00:00:00');
