-- name: Peak reached after midnight
-- checks: Plays still running from before midnight count at a moment after it: the peak is reached at 00:10 and 00:05 with plays started the evening before.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (92, 'standard'), (91, 'basic'), (90, 'standard');
INSERT INTO plays VALUES
    (903, 90, 'tablet', '2025-02-15 00:10:00', 1800),
    (901, 90, 'tv',     '2025-02-14 23:30:00', 7200),
    (902, 90, 'mobile', '2025-02-14 23:50:00', 3600),
    (912, 91, 'mobile', '2025-02-15 00:05:00', 600),
    (911, 91, 'tv',     '2025-02-14 23:45:00', 1800),
    (921, 92, 'tv',     '2025-02-14 22:00:00', 3600),
    (922, 92, 'web',    '2025-02-14 23:30:00', 3600),
    (923, 92, 'mobile', '2025-02-15 00:20:00', 1200);
