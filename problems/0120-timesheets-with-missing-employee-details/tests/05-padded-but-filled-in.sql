-- name: Padded but filled in
-- checks: Values with spaces around or inside them, and words that only look blank (a dash, a zero, n/a), are filled in; only one record has a gap.
INSERT INTO employees VALUES
    (61, 'Ruth Delaney', '  Quantity surveyor ', 'CC-210'),
    (62, 'Femi Adeyemi', 'Health and safety lead', ' CC-450'),
    (63, 'Kwame Asante', '-', 'CC-450'),
    (64, 'Clara Novak', 'n/a', '0'),
    (65, 'Ines Duarte', 'Surveyor', ' ');

INSERT INTO timesheets VALUES
    (3401, 61, '2025-03-10', 37.5),
    (3402, 62, '2025-03-10', 37.5),
    (3403, 63, '2025-03-10', 37.5),
    (3404, 64, '2025-03-10', 37.5),
    (3405, 65, '2025-03-10', 37.5);
