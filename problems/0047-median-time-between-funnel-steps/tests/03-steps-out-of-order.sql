-- name: Steps out of order
-- checks: A first signup before the first click, and a first purchase before the signup, are out of order and not counted (later repeats do not rescue them); steps in the same minute are in order, with a gap of 0.
INSERT INTO site_events VALUES
    (1,  1020, 'signup',   '2025-07-01 09:00:00'),
    (2,  1020, 'ad_click', '2025-07-02 10:00:00'),
    (3,  1020, 'signup',   '2025-07-02 10:30:00'),
    (4,  1020, 'purchase', '2025-07-02 11:00:00'),
    (5,  1021, 'ad_click', '2025-07-03 10:00:00'),
    (6,  1021, 'purchase', '2025-07-03 10:20:00'),
    (7,  1021, 'signup',   '2025-07-03 10:45:00'),
    (8,  1021, 'purchase', '2025-07-04 09:00:00'),
    (9,  1022, 'ad_click', '2025-07-04 12:00:00'),
    (10, 1022, 'signup',   '2025-07-04 12:00:00'),
    (11, 1022, 'purchase', '2025-07-04 12:30:00'),
    (12, 1023, 'ad_click', '2025-07-05 09:00:00'),
    (13, 1023, 'signup',   '2025-07-05 09:50:00'),
    (14, 1023, 'purchase', '2025-07-05 10:00:00'),
    (15, 1024, 'ad_click', '2025-07-06 14:00:00'),
    (16, 1024, 'signup',   '2025-07-06 16:00:00'),
    (17, 1024, 'purchase', '2025-07-06 16:00:00');
