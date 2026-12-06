-- name: Skipped steps
-- checks: A guest purchase with no signup, and a signup and purchase with no ad click, are in neither transition; a visitor who signed up but never bought still counts for the first one.
INSERT INTO site_events VALUES
    (1,  1040, 'ad_click',   '2025-09-01 09:00:00'),
    (2,  1040, 'purchase',   '2025-09-01 09:40:00'),
    (3,  1042, 'ad_click',   '2025-09-01 10:00:00'),
    (4,  1042, 'signup',     '2025-09-01 10:30:00'),
    (5,  1042, 'purchase',   '2025-09-01 11:30:00'),
    (6,  1043, 'ad_click',   '2025-09-02 07:00:00'),
    (7,  1043, 'page_view',  '2025-09-02 07:05:00'),
    (8,  1044, 'ad_click',   '2025-09-02 08:00:00'),
    (9,  1044, 'signup',     '2025-09-02 09:00:00'),
    (10, 1044, 'basket_add', '2025-09-02 09:10:00'),
    (11, 1041, 'signup',     '2025-09-02 12:00:00'),
    (12, 1041, 'purchase',   '2025-09-02 12:20:00'),
    (13, 1045, 'signup',     '2025-09-03 15:00:00'),
    (14, 1045, 'page_view',  '2025-09-03 15:02:00');
