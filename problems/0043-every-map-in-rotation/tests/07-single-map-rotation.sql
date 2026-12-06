-- name: Only one map in rotation
-- checks: With a single rotation map, everyone who has played it qualifies, however few matches; retired maps and players with no matches change nothing.
INSERT INTO players VALUES
    (3601, 'thistledown'),
    (3602, 'marrowfen'),
    (3603, 'quillback'),
    (3604, 'umberlake'),
    (3605, 'wickerjay');

INSERT INTO maps VALUES
    (1, 'Hollow Spire', false),
    (2, 'Old Mill',     false),
    (3, 'Frostvault',   true);

INSERT INTO matches VALUES
    (800701, 3, 'ranked', '2025-11-01 19:00:00'),
    (800702, 3, 'casual', '2025-11-02 20:30:00'),
    (800703, 1, 'ranked', '2024-06-10 18:00:00'),
    (800704, 2, 'ranked', '2024-07-22 21:15:00'),
    (800705, 3, 'ranked', '2025-11-03 19:45:00');

INSERT INTO match_players VALUES
    (800701, 3601, 'win'),
    (800702, 3601, 'loss'),
    (800703, 3602, 'win'),
    (800703, 3603, 'loss'),
    (800704, 3602, 'loss'),
    (800705, 3603, 'left_early');
