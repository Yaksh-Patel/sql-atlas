-- name: Weapons before assists
-- checks: With a weapon of one or more words before the assist, the assister is not at a fixed word position; the assister must be read from the (assist: …) part.
INSERT INTO match_log VALUES
    (800201,  1, '[00:00] match start'),
    (800201,  2, '[00:35] Juniper eliminated Drift with frost bow (assist: Cask)'),
    (800201,  3, '[01:02] Cask eliminated Juniper with bow (assist: Sablewing)'),
    (800201,  4, '[01:48] Drift eliminated Sablewing with long handled scythe (assist: Juniper)'),
    (800201,  5, '[02:20] Sablewing eliminated Cask (assist: Drift)'),
    (800201,  6, '[02:51] Juniper eliminated Cask with frost bow'),
    (800201,  7, '[03:33] Drift eliminated Juniper with spear (assist: Cask)'),
    (800201,  8, '[04:10] Sablewing eliminated Drift with frost bow (assist: Cask)'),
    (800201,  9, '[05:00] match end');
