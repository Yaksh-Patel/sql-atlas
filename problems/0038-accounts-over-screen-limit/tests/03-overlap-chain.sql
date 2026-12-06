-- name: One long play, several short ones
-- checks: Plays that each overlap a long play but not each other are never all running at once; counting overlapping pairs overstates the peak.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (20, 'standard'), (21, 'basic'), (22, 'premium');
INSERT INTO plays VALUES
    (203, 20, 'mobile', '2024-04-12 21:15:00', 1800),
    (224, 22, 'web',    '2024-04-14 20:15:00', 7200),
    (212, 21, 'web',    '2024-04-13 10:05:00', 1500),
    (201, 20, 'tv',     '2024-04-12 18:00:00', 14400),
    (221, 22, 'tv',     '2024-04-14 20:00:00', 7200),
    (213, 21, 'mobile', '2024-04-13 09:50:00', 1200),
    (225, 22, 'tablet', '2024-04-14 20:20:00', 7200),
    (202, 20, 'tablet', '2024-04-12 20:00:00', 3600),
    (222, 22, 'mobile', '2024-04-14 20:05:00', 7200),
    (211, 21, 'tv',     '2024-04-13 09:00:00', 3600),
    (204, 20, 'mobile', '2024-04-12 18:30:00', 3600),
    (223, 22, 'mobile', '2024-04-14 20:10:00', 7200);
