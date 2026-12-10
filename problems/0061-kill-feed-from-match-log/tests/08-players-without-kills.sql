-- name: Players without kills
-- checks: A player who only died, or who only assisted, still gets a row with 0 kills; the board covers every handle in a kill line, not just the killers.
INSERT INTO match_log VALUES
    (800801,  1, '[00:00] match start'),
    (800801,  2, '[00:45] Sablewing eliminated Ember_5 with bow (assist: Rook_44)'),
    (800801,  3, '[01:30] Sablewing eliminated Drift (assist: Rook_44)'),
    (800801,  4, '[02:15] Ember_5: so close'),
    (800801,  5, '[02:40] Drift eliminated Ember_5'),
    (800801,  6, '[03:25] Sablewing eliminated Ember_5 with bow'),
    (800801,  7, '[04:00] match end'),
    (800802,  1, '[00:00] match start'),
    (800802,  2, '[01:05] Cask eliminated Juniper (assist: Tallow)'),
    (800802,  3, '[02:20] match end');
