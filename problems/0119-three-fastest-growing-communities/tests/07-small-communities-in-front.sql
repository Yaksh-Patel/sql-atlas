-- name: Small communities in front
-- checks: Four small communities grew several times over, but none had 100 posts in 2024: places 1 to 3 go to the larger ones. The community that gained most posts is only fourth by percentage.
INSERT INTO communities VALUES
    (261, 'Sourdough Circle'),
    (262, 'Crochet Corner'),
    (263, 'Balcony Herbs'),
    (264, 'Visible Mending'),
    (265, 'Pickle and Ferment'),
    (266, 'Rose Pruners'),
    (267, 'Lino Printing'),
    (268, 'Weeknight Curries');

INSERT INTO community_monthly_posts VALUES
    (261, '2024-03-01', 4),
    (262, '2024-04-01', 12),
    (263, '2025-05-01', 310),
    (264, '2025-06-01', 480),
    (263, '2024-05-01', 30),
    (267, '2025-07-01', 640),
    (267, '2024-07-01', 500),
    (261, '2025-03-01', 60),
    (264, '2024-06-01', 80),
    (266, '2025-02-01', 210),
    (265, '2024-01-01', 4000),
    (268, '2024-08-01', 240),
    (268, '2025-08-01', 290),
    (262, '2025-04-01', 140),
    (266, '2024-02-01', 150),
    (265, '2025-01-01', 4600);
