-- name: Admissions and discharges on the dot
-- checks: Stays that start or end exactly at 07:00, 15:00 or 23:00: a patient counts from the handover they arrive at, and not at the handover they leave at.
INSERT INTO wards VALUES
    (13, 'Alder'),
    (14, 'Birch');
INSERT INTO stays VALUES
    (20101, 1102, 13, '2024-06-10 07:00:00', '2024-06-10 15:00:00'),
    (20102, 1109, 13, '2024-06-10 15:00:00', '2024-06-11 07:00:00'),
    (20103, 1115, 13, '2024-06-09 23:00:00', '2024-06-10 23:00:00'),
    (20104, 1120, 13, '2024-06-11 07:00:00', '2024-06-11 23:00:00'),
    (20105, 1127, 14, '2024-06-10 06:45:00', '2024-06-10 07:00:00'),
    (20106, 1131, 14, '2024-06-10 23:00:00', '2024-06-11 15:00:00'),
    (20107, 1138, 14, '2024-06-11 15:00:00', '2024-06-12 07:00:00');
INSERT INTO report_period VALUES
    ('2024-06-10', '2024-06-11');
