-- name: No one buys in order
-- checks: No visitor reaches the purchase step in order: the signup_to_purchase row is still there, with 0 visitors and a NULL median.
INSERT INTO site_events VALUES
    (1, 1080, 'ad_click',  '2025-12-01 09:00:00'),
    (2, 1080, 'signup',    '2025-12-01 09:40:00'),
    (3, 1081, 'ad_click',  '2025-12-01 10:00:00'),
    (4, 1081, 'purchase',  '2025-12-01 10:30:00'),
    (5, 1081, 'signup',    '2025-12-01 11:00:00'),
    (6, 1082, 'signup',    '2025-12-02 08:00:00'),
    (7, 1082, 'purchase',  '2025-12-02 09:00:00'),
    (8, 1083, 'ad_click',  '2025-12-02 12:00:00'),
    (9, 1083, 'page_view', '2025-12-02 12:01:00');
