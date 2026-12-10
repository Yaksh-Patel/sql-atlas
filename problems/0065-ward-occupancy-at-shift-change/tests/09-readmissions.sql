-- name: Readmissions and stays outside the period
-- checks: A patient with two separate stays on the same ward counts during each one and not in the gap; stays that end before the first handover or start after the last one never count, and a still-open stay that began after the period adds nothing.
INSERT INTO wards VALUES
    (16, 'Elm'),
    (17, 'Hawthorn');
INSERT INTO stays VALUES
    (20801, 1802, 16, '2025-05-12 05:00:00', '2025-05-12 13:00:00'),
    (20802, 1802, 16, '2025-05-13 09:00:00', '2025-05-13 17:30:00'),
    (20803, 1809, 16, '2025-05-11 08:00:00', '2025-05-12 06:59:00'),
    (20804, 1815, 16, '2025-05-13 23:15:00', NULL),
    (20805, 1820, 17, '2025-05-10 10:00:00', '2025-05-15 10:00:00'),
    (20806, 1820, 17, '2025-05-16 10:00:00', NULL),
    (20807, 1827, 17, '2025-05-12 23:00:00', '2025-05-13 07:00:00');
INSERT INTO report_period VALUES
    ('2025-05-12', '2025-05-13');
