-- name: Unknown durations
-- checks: Plays with a NULL duration are neither plays nor zeros; a genre whose only plays are unknown is left out, and so is a genre with no plays.
INSERT INTO titles VALUES
    (540, 'Harbour Lights', 'drama'),
    (541, 'River Glass',    'drama'),
    (550, 'Paper Comets',   'animation'),
    (560, 'The Far Signal', 'sci_fi');

INSERT INTO plays VALUES
    (60, 1, 540, 4200),
    (61, 2, 540, NULL),
    (62, 3, 541, 3600),
    (63, 4, 541, NULL),
    (64, 5, 540, 1800),
    (65, 6, 541, NULL),
    (66, 7, 550, NULL),
    (67, 8, 550, NULL);
