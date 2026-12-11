-- name: Event ids out of time order
-- checks: A visitor's first event of a step is the earliest by occurred_at, even when a later repeat has a smaller event_id.
INSERT INTO site_events VALUES
    (1, 2001, 'ad_click', '2025-05-05 09:00:00'),
    (2, 2001, 'signup',   '2025-05-05 09:10:00'),
    (3, 2001, 'purchase', '2025-05-05 12:00:00'),
    (4, 2003, 'ad_click', '2025-05-05 13:00:00'),
    (5, 2002, 'ad_click', '2025-05-05 10:00:00'),
    (6, 2002, 'signup',   '2025-05-05 09:30:00'),
    (7, 2003, 'signup',   '2025-05-05 14:10:00'),
    (8, 2001, 'purchase', '2025-05-05 09:40:00'),
    (9, 2002, 'ad_click', '2025-05-05 09:00:00');
