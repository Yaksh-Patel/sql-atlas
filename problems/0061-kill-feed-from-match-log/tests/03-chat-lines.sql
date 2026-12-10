-- name: Chat about eliminations
-- checks: Chat lines that quote or mention eliminations ("Ember_5 eliminated me") are not kill lines; only whole lines in the kill shape count.
INSERT INTO match_log VALUES
    (800301,  1, '[00:00] match start'),
    (800301,  2, '[00:28] Ember_5 eliminated Sablewing with bow'),
    (800301,  3, '[00:40] Sablewing: Ember_5 eliminated me'),
    (800301,  4, '[01:15] Rook_44 eliminated Ember_5 (assist: Cask)'),
    (800301,  5, '[01:20] Ember_5: gg Rook_44 eliminated me with spear'),
    (800301,  6, '[02:02] Cask: lol Rook_44 eliminated Ember_5 again'),
    (800301,  7, '[02:44] Sablewing eliminated Cask with spear'),
    (800301,  8, '[03:09] Cask: Sablewing eliminated Cask'),
    (800301,  9, '[03:50] Rook_44 eliminated Sablewing'),
    (800301, 10, '[04:30] match end'),
    (800302,  1, '[00:00] match start'),
    (800302,  2, '[00:59] Drift: anyone eliminated yet'),
    (800302,  3, '[01:31] Drift eliminated Tallow with axe'),
    (800302,  4, '[02:12] Tallow: Drift eliminated Tallow with axe'),
    (800302,  5, '[03:00] match end');
