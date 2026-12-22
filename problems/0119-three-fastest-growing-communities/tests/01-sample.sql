-- name: Sample
-- checks: The example from the statement (community 201), a community that went from 1 post to 5, one that started in 2025, one that shrank, and four that take part for three places.
INSERT INTO communities VALUES
    (201, 'Allotment Growers'),
    (202, 'Sourdough Circle'),
    (203, 'Crochet Corner'),
    (204, 'Balcony Herbs'),
    (205, 'Visible Mending'),
    (206, 'Pickle and Ferment'),
    (207, 'Rose Pruners');

INSERT INTO community_monthly_posts VALUES
    (205, '2024-04-01', 260),
    (201, '2025-11-01', 180),
    (203, '2025-01-01', 2),
    (202, '2025-08-01', 120),
    (206, '2024-02-01', 250),
    (201, '2024-03-01', 120),
    (205, '2025-05-01', 450),
    (203, '2024-12-01', 1),
    (202, '2024-05-01', 60),
    (206, '2025-09-01', 170),
    (207, '2025-07-01', 450),
    (201, '2024-07-01', 140),
    (202, '2024-09-01', 60),
    (205, '2024-08-01', 240),
    (201, '2024-10-01', 140),
    (203, '2025-03-01', 3),
    (207, '2024-01-01', 1000),
    (201, '2025-02-01', 200),
    (201, '2025-06-01', 160),
    (202, '2025-04-01', 90),
    (207, '2025-01-01', 700),
    (206, '2025-03-01', 130),
    (204, '2025-06-01', 300);
