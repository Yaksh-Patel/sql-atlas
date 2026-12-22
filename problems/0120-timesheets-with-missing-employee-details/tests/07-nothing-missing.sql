-- name: Nothing missing
-- checks: Every timesheet has a complete employee, so the result is empty, though an incomplete employee without timesheets exists.
INSERT INTO employees VALUES
    (81, 'Pia Holm', 'Architect', 'CC-330'),
    (82, 'Yusuf Kaya', 'Architect', 'CC-330'),
    (83, 'Tess Arden', NULL, '');

INSERT INTO timesheets VALUES
    (3601, 81, '2025-10-06', 37.5),
    (3602, 82, '2025-10-06', 37.5),
    (3603, 81, '2025-10-13', 30.0);
