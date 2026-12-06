-- name: Repeated events
-- checks: Visitors who clicked, signed up or bought more than once: only the first event of each step counts, and each visitor counts once per transition.
INSERT INTO site_events VALUES
    (1,  1010, 'ad_click',  '2025-06-02 10:00:00'),
    (2,  1011, 'ad_click',  '2025-06-02 12:00:00'),
    (3,  1011, 'ad_click',  '2025-06-02 12:30:00'),
    (4,  1011, 'ad_click',  '2025-06-02 13:00:00'),
    (5,  1011, 'signup',    '2025-06-02 13:10:00'),
    (6,  1011, 'purchase',  '2025-06-02 14:00:00'),
    (7,  1010, 'ad_click',  '2025-06-02 18:00:00'),
    (8,  1012, 'ad_click',  '2025-06-03 08:00:00'),
    (9,  1012, 'signup',    '2025-06-03 08:40:00'),
    (10, 1010, 'signup',    '2025-06-03 09:00:00'),
    (11, 1010, 'signup',    '2025-06-03 09:02:00'),
    (12, 1010, 'purchase',  '2025-06-03 20:00:00'),
    (13, 1010, 'purchase',  '2025-06-04 10:00:00'),
    (14, 1013, 'ad_click',  '2025-06-04 15:00:00'),
    (15, 1013, 'page_view', '2025-06-04 15:01:00'),
    (16, 1013, 'signup',    '2025-06-04 15:20:00'),
    (17, 1012, 'purchase',  '2025-06-05 08:40:00'),
    (18, 1012, 'purchase',  '2025-06-05 09:00:00'),
    (19, 1013, 'ad_click',  '2025-06-05 09:00:00'),
    (20, 1012, 'purchase',  '2025-06-07 16:30:00');
