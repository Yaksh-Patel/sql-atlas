-- name: Sample
-- checks: The example from the statement: two matches with weapons, assists, a fall, chat lines (one mentioning an elimination), a cut-off line, a handle in two cases and a tie for first.
INSERT INTO match_log VALUES
    (800101,  1, '[00:00] match start'),
    (800101,  2, '[00:41] Vex_7 eliminated Moss with bow'),
    (800101,  3, '[01:12] Kito eliminated Vex_7 (assist: Moss)'),
    (800101,  4, '[01:30] Moss: nice one'),
    (800101,  5, '[02:05] Wren_3 eliminated Kito with throwing axe (assist: vex_7)'),
    (800101,  6, '[02:47] Moss eliminated moss with lava'),
    (800101,  7, '[03:10] Vex_7 eliminated Wren_3'),
    (800101,  8, '[03:55] Kito eliminated Moss with bow (assist: Wren_3)'),
    (800101,  9, '[04:20] Wren_3 eliminated Vex_7 (assist: Mo'),
    (800101, 10, '[05:00] match end'),
    (800102,  1, '[00:00] match start'),
    (800102,  2, '[00:52] Tallow eliminated Quillon with crossbow'),
    (800102,  3, '[01:40] Brask_22 eliminated Tallow (assist: Ochre)'),
    (800102,  4, '[02:15] Quillon: Tallow eliminated me again'),
    (800102,  5, '[02:58] Ochre eliminated Brask_22 with war hammer'),
    (800102,  6, '[03:31] quillon eliminated Ochre (assist: Brask_22)'),
    (800102,  7, '[04:44] match end');
