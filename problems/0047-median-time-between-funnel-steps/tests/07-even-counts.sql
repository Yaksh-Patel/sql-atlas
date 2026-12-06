-- name: Even counts
-- checks: Six and four visitors per transition: the median is the mean of the two middle gaps, not the lower one.
INSERT INTO site_events VALUES
    (1,  1060, 'ad_click', '2025-11-03 09:00:00'),
    (2,  1060, 'signup',   '2025-11-03 09:10:00'),
    (3,  1060, 'purchase', '2025-11-03 09:25:00'),
    (4,  1061, 'ad_click', '2025-11-03 10:00:00'),
    (5,  1061, 'signup',   '2025-11-03 10:20:00'),
    (6,  1061, 'purchase', '2025-11-03 10:45:00'),
    (7,  1062, 'ad_click', '2025-11-03 11:00:00'),
    (8,  1062, 'signup',   '2025-11-03 11:30:00'),
    (9,  1063, 'ad_click', '2025-11-04 08:00:00'),
    (10, 1063, 'signup',   '2025-11-04 08:50:00'),
    (11, 1063, 'purchase', '2025-11-04 09:25:00'),
    (12, 1064, 'ad_click', '2025-11-04 13:00:00'),
    (13, 1064, 'signup',   '2025-11-04 14:20:00'),
    (14, 1065, 'ad_click', '2025-11-05 16:00:00'),
    (15, 1065, 'signup',   '2025-11-05 18:10:00'),
    (16, 1065, 'purchase', '2025-11-06 10:50:00');
