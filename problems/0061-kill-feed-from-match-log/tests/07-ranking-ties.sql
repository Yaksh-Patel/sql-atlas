-- name: Ranking ties
-- checks: Players level on kills are split by assists; players level on both share a position and the next one skips (1, 2, 2, 4); assists are not counted as kills.
INSERT INTO match_log VALUES
    (800701,  1, '[00:00] match start'),
    (800701,  2, '[00:31] Tallow eliminated Quillon (assist: Ochre)'),
    (800701,  3, '[01:02] Ochre eliminated Brask_22 (assist: Quillon)'),
    (800701,  4, '[01:40] Quillon eliminated Tallow (assist: Ochre)'),
    (800701,  5, '[02:13] Brask_22 eliminated Ochre (assist: Tallow)'),
    (800701,  6, '[02:52] Tallow eliminated Brask_22 with bow'),
    (800701,  7, '[03:30] Ochre eliminated Tallow (assist: Brask_22)'),
    (800701,  8, '[04:01] Quillon eliminated Ochre (assist: Brask_22)'),
    (800701,  9, '[04:45] match end'),
    (800702,  1, '[00:00] match start'),
    (800702,  2, '[00:40] Drift eliminated Cask (assist: Juniper)'),
    (800702,  3, '[01:15] Cask eliminated Drift (assist: Juniper)'),
    (800702,  4, '[01:52] Juniper eliminated Rook_44'),
    (800702,  5, '[02:30] Rook_44 eliminated Juniper (assist: Cask)'),
    (800702,  6, '[03:10] match end');
