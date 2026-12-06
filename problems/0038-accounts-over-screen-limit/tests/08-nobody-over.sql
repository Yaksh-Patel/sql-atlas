-- name: Nobody over the limit
-- checks: Accounts that reach but never pass their screen limit are not listed, so the result is empty.
INSERT INTO plans VALUES ('basic', 1), ('standard', 2), ('premium', 4);
INSERT INTO viewers VALUES (80, 'basic'), (81, 'standard'), (82, 'premium'), (83, 'standard');
INSERT INTO plays VALUES
    (825, 82, 'tv',     '2025-05-03 21:00:00', 600),
    (801, 80, 'tv',     '2025-05-02 19:00:00', 3600),
    (833, 83, 'web',    '2025-05-04 18:10:00', NULL),
    (812, 81, 'mobile', '2025-05-02 20:30:00', 3600),
    (821, 82, 'tv',     '2025-05-03 20:00:00', 3600),
    (802, 80, 'tv',     '2025-05-02 20:00:00', 3600),
    (834, 83, 'tablet', '2025-05-04 18:30:00', 0),
    (822, 82, 'tablet', '2025-05-03 20:00:00', 3600),
    (811, 81, 'tv',     '2025-05-02 20:00:00', 3600),
    (831, 83, 'tv',     '2025-05-04 18:00:00', 3600),
    (823, 82, 'mobile', '2025-05-03 20:15:00', 3600),
    (803, 80, 'mobile', '2025-05-03 07:00:00', 900),
    (813, 81, 'tablet', '2025-05-02 21:00:00', 1800),
    (824, 82, 'web',    '2025-05-03 20:30:00', 3600),
    (832, 83, 'mobile', '2025-05-04 18:20:00', 1800);
