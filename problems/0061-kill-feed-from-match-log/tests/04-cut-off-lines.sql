-- name: Cut-off lines
-- checks: Lines cut off part-way (inside an assist, a keyword or the clock) are ignored even when they start like a kill; a match whose only kill-like lines are cut off has no rows.
INSERT INTO match_log VALUES
    (800401,  1, '[00:00] match start'),
    (800401,  2, '[00:44] Kito eliminated Moss with axe'),
    (800401,  3, '[01:30] Kito eliminated Vex_7 (assist: Mo'),
    (800401,  4, '[02:05] Moss eliminated Kito'),
    (800401,  5, '[02:40] Vex_7 elimin'),
    (800401,  6, '[03:12] Moss eliminated Vex_7 wi'),
    (800401,  7, '[03:58] Vex_7 eliminated Kito with bow (assist: Moss)'),
    (800401,  8, '[04:3'),
    (800401,  9, '[05:00] match end'),
    (800402,  1, '[00:00] match start'),
    (800402,  2, '[01:10] Ochre eliminated Quillon (assist: Tal'),
    (800402,  3, '[01:55] Quillon eliminated Ochre wit'),
    (800402,  4, '[02:30] match end');
