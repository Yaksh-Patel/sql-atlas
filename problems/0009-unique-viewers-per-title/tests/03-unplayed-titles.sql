-- name: Titles nobody has played
-- checks: Titles with no plays appear with 0 viewers and 0 plays; here nobody plays a title twice.
INSERT INTO titles VALUES
    (520, 'Kettle Hole'),
    (521, 'Orchard Keepers'),
    (522, 'Gull Island'),
    (523, 'Seams of Tin'),
    (524, 'Fieldwork');

INSERT INTO plays VALUES
    (201, 31, 521, '2025-01-10 19:00:00'),
    (202, 32, 521, '2025-01-10 20:30:00'),
    (203, 33, 523, '2025-01-11 21:00:00'),
    (204, 31, 523, '2025-01-12 22:10:00'),
    (205, 34, 523, '2025-01-13 08:05:00');
