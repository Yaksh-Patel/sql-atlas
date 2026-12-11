-- name: Lines that are nearly kill lines
-- checks: A chat line that starts with "eliminated", a chat line quoting a whole kill line, and lines cut off just after a space (after the victim, after "with", inside the weapon) are all ignored.
INSERT INTO match_log VALUES
    (801001, 1, '[00:00] match start'),
    (801001, 2, '[00:35] Kito eliminated Moss with bow'),
    (801001, 3, '[00:50] Moss: eliminated Kito'),
    (801001, 4, '[01:20] Vex_7 eliminated Kito with frost '),
    (801001, 5, '[01:45] Vex_7 eliminated Kito with '),
    (801001, 6, '[02:10] Moss eliminated Vex_7 '),
    (801001, 7, '[02:30] Kito: [00:35] Kito eliminated Moss with bow'),
    (801001, 8, '[03:05] Moss eliminated Kito (assist: Vex_7)'),
    (801001, 9, '[04:00] match end');
