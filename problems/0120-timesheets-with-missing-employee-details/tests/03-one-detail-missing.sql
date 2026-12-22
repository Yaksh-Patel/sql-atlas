-- name: One detail missing
-- checks: Every number is known. NULL, empty and all-spaces values, first in the job title only, then in the cost centre only.
INSERT INTO employees VALUES
    (31, 'Aisha Demir', NULL, 'CC-210'),
    (32, 'George Park', '', 'CC-210'),
    (33, 'Freya Hughes', '   ', 'CC-210'),
    (34, 'Kofi Boateng', 'Graduate engineer', NULL),
    (35, 'Elif Iqbal', 'Graduate engineer', ''),
    (36, 'Marcus Moore', 'Graduate engineer', '  '),
    (37, 'Clara Lindqvist', 'Graduate engineer', 'CC-215');

INSERT INTO timesheets VALUES
    (3201, 31, '2025-05-05', 37.5),
    (3202, 32, '2025-05-05', 37.5),
    (3203, 33, '2025-05-05', 37.5),
    (3204, 34, '2025-05-05', 37.5),
    (3205, 35, '2025-05-05', 37.5),
    (3206, 36, '2025-05-05', 37.5),
    (3207, 37, '2025-05-05', 37.5);
