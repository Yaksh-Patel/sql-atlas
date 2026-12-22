-- name: Numbers nobody has
-- checks: Every employee is complete; the only problems are unknown numbers, two of them typed twice, and two timesheets with no number.
INSERT INTO employees VALUES
    (21, 'Lena Hoffmann', 'Bid writer', 'CC-410'),
    (22, 'Dev Malhotra', 'Acoustic engineer', 'CC-220'),
    (23, 'Nadia Petrova', 'Office manager', 'CC-900');

INSERT INTO timesheets VALUES
    (3101, 21, '2025-02-03', 37.5),
    (3102, 212, '2025-02-03', 37.5),
    (3103, 22, '2025-02-03', 37.5),
    (3104, 212, '2025-02-10', 36.0),
    (3105, NULL, '2025-02-10', 20.0),
    (3106, 0, '2025-02-10', 8.0),
    (3107, 23, '2025-02-10', 37.5),
    (3108, NULL, '2025-02-17', 20.0),
    (3109, 0, '2025-02-17', 7.5);
