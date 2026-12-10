-- name: Falls
-- checks: A player who eliminates themselves, in any mix of cases, gets a death and no kill; a player whose only lines are falls still gets a row with 0 kills.
INSERT INTO match_log VALUES
    (800501,  1, '[00:00] match start'),
    (800501,  2, '[00:30] Nimbletoe eliminated nimbletoe with lava'),
    (800501,  3, '[01:05] Fennel_9 eliminated Brask_22 with crossbow'),
    (800501,  4, '[01:47] FENNEL_9 eliminated Fennel_9'),
    (800501,  5, '[02:20] Brask_22 eliminated Juniper (assist: Fennel_9)'),
    (800501,  6, '[02:58] Nimbletoe eliminated Nimbletoe with spikes'),
    (800501,  7, '[03:31] Juniper eliminated Juniper'),
    (800501,  8, '[04:05] Juniper eliminated Brask_22 with axe'),
    (800501,  9, '[05:00] match end'),
    (800502,  1, '[00:00] match start'),
    (800502,  2, '[00:50] Ochre eliminated ochre with lava'),
    (800502,  3, '[01:20] Ochre eliminated Ochre with lava'),
    (800502,  4, '[02:00] match end');
