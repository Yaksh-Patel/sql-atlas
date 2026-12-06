-- name: Plays started at the same second
-- checks: Plays that start at the same instant are all running at that instant, including when other plays end at that same instant.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (60, 'standard'), (61, 'premium'), (62, 'basic');
INSERT INTO plays VALUES
    (617, 61, 'mobile', '2024-09-14 21:00:00', 1800),
    (602, 60, 'mobile', '2024-09-14 20:00:00', 1800),
    (622, 62, 'mobile', '2024-09-15 08:00:00', 1200),
    (613, 61, 'web',    '2024-09-14 19:20:00', 10800),
    (611, 61, 'tv',     '2024-09-14 19:00:00', 7200),
    (603, 60, 'tablet', '2024-09-14 20:00:00', 3600),
    (615, 61, 'tv',     '2024-09-14 21:00:00', 3600),
    (621, 62, 'tv',     '2024-09-15 08:00:00', 1500),
    (614, 61, 'mobile', '2024-09-14 19:30:00', 10800),
    (601, 60, 'tv',     '2024-09-14 20:00:00', 5400),
    (616, 61, 'tablet', '2024-09-14 21:00:00', 3600),
    (612, 61, 'tablet', '2024-09-14 19:10:00', 6600);
