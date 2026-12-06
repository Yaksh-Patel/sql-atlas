-- name: Unknown and zero durations
-- checks: Plays with a NULL duration are left out entirely, an account with only such plays never appears, and a 0-second play is never running.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (30, 'basic'), (31, 'standard'), (32, 'standard'), (33, 'basic');
INSERT INTO plays VALUES
    (332, 33, 'mobile', '2024-02-05 19:30:00', NULL),
    (322, 32, 'web',    '2024-02-04 18:20:00', 600),
    (302, 30, 'mobile', '2024-02-02 20:30:00', 3600),
    (312, 31, 'mobile', '2024-02-03 21:30:00', 0),
    (324, 32, 'tablet', '2024-02-04 17:50:00', NULL),
    (311, 31, 'tv',     '2024-02-03 21:00:00', 2400),
    (331, 33, 'tv',     '2024-02-05 19:00:00', NULL),
    (321, 32, 'tv',     '2024-02-04 18:00:00', 3600),
    (301, 30, 'tv',     '2024-02-02 20:00:00', NULL),
    (313, 31, 'web',    '2024-02-03 21:20:00', 1800),
    (323, 32, 'mobile', '2024-02-04 18:10:00', 3600);
