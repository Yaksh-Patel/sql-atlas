-- name: Back-to-back plays
-- checks: A play that ends at the exact second another starts does not overlap it; ends must be processed before starts at the same instant.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (10, 'basic'), (11, 'standard'), (12, 'standard'), (13, 'premium');
INSERT INTO plays VALUES
    (133, 13, 'mobile', '2024-06-09 19:30:00', 3600),
    (102, 10, 'tv',     '2024-06-07 21:10:00', 600),
    (123, 12, 'tv',     '2024-06-08 23:00:00', 1800),
    (111, 11, 'mobile', '2024-06-07 20:15:00', 4500),
    (130, 13, 'tv',     '2024-06-09 18:00:00', 5400),
    (101, 10, 'tv',     '2024-06-07 20:00:00', 1800),
    (121, 12, 'tablet', '2024-06-08 22:40:00', 1200),
    (113, 11, 'mobile', '2024-06-07 19:30:00', 2700),
    (131, 13, 'tablet', '2024-06-09 18:10:00', 7200),
    (105, 10, 'tv',     '2024-06-07 20:30:00', 2400),
    (120, 12, 'tv',     '2024-06-08 22:00:00', 3600),
    (110, 11, 'tv',     '2024-06-07 19:00:00', 7200),
    (134, 13, 'mobile', '2024-06-09 18:20:00', 7200),
    (122, 12, 'web',    '2024-06-08 22:20:00', 3600),
    (132, 13, 'web',    '2024-06-09 18:30:00', 7200);
