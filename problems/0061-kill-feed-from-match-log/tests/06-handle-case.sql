-- name: Handles in different cases
-- checks: Vex_7, vex_7 and VEX_7 are one player, as are Moss and moss; handles come out in lower case and their counts are added together.
INSERT INTO match_log VALUES
    (800601,  1, '[00:00] match start'),
    (800601,  2, '[00:22] Vex_7 eliminated Moss with bow'),
    (800601,  3, '[00:58] vex_7 eliminated Kito'),
    (800601,  4, '[01:34] moss eliminated VEX_7 (assist: kito)'),
    (800601,  5, '[02:11] VEX_7 eliminated MOSS (assist: Wren_3)'),
    (800601,  6, '[02:49] Wren_3 eliminated vex_7 with spear (assist: Moss)'),
    (800601,  7, '[03:20] KITO eliminated wren_3'),
    (800601,  8, '[03:56] Moss eliminated Kito (assist: WREN_3)'),
    (800601,  9, '[04:40] match end');
