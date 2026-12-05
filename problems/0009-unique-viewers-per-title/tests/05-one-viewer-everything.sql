-- name: One viewer watches everything twice
-- checks: A single viewer with two plays of every title gives 1 viewer and 2 plays per title.
INSERT INTO titles VALUES
    (540, 'The Cartographers'),
    (541, 'Turning Tides'),
    (542, 'Dust and Diesel'),
    (543, 'River of Slate');

INSERT INTO plays VALUES
    (301, 9, 540, '2023-11-04 10:00:00'),
    (302, 9, 541, '2023-11-04 12:00:00'),
    (303, 9, 542, '2023-11-04 14:00:00'),
    (304, 9, 543, '2023-11-04 16:00:00'),
    (305, 9, 543, '2023-11-05 10:00:00'),
    (306, 9, 542, '2023-11-05 12:00:00'),
    (307, 9, 541, '2023-11-05 14:00:00'),
    (308, 9, 540, '2023-11-05 16:00:00');
