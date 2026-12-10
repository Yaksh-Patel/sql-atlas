-- name: Patients still on the ward
-- checks: A NULL discharged_at means the patient hasn't left, so they count at every handover from their admission on, including some admitted long before the period.
INSERT INTO wards VALUES
    (15, 'Cedar'),
    (16, 'Elm');
INSERT INTO stays VALUES
    (20201, 1203, 15, '2024-09-02 18:20:00', NULL),
    (20202, 1210, 15, '2024-09-14 09:45:00', NULL),
    (20203, 1218, 15, '2024-09-15 10:00:00', '2024-09-16 12:30:00'),
    (20204, 1225, 16, '2024-08-28 14:15:00', NULL),
    (20205, 1232, 16, '2024-09-15 23:00:00', NULL),
    (20206, 1239, 16, '2024-09-16 02:00:00', '2024-09-16 08:45:00');
INSERT INTO report_period VALUES
    ('2024-09-15', '2024-09-16');
