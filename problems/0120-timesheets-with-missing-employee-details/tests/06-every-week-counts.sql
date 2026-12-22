-- name: Every week counts
-- checks: The same employee with a gap files several timesheets, one of them for no hours, and two for the same week: each is its own row. An incomplete employee with no timesheet is not listed.
INSERT INTO employees VALUES
    (71, 'Bram de Wit', 'Modeller', NULL),
    (72, 'Siobhan Kerr', 'Modeller', 'CC-340'),
    (73, 'Anton Reyes', NULL, NULL),
    (74, 'Mei Tan', ' ', 'CC-340');

INSERT INTO timesheets VALUES
    (3501, 71, '2025-06-02', 37.5),
    (3502, 71, '2025-06-09', 0.0),
    (3503, 71, '2025-06-09', 12.0),
    (3504, 72, '2025-06-02', 37.5),
    (3505, 74, '2025-06-02', 37.5),
    (3506, 74, '2025-06-16', 37.5);
