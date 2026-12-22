-- name: Equal growth
-- checks: Exactly equal growth at the top and at the third-place cut: more posts in 2025 wins, whichever id is lower, and communities equal on both go in order of id. Never more than three rows.
INSERT INTO communities VALUES
    (244, 'Weeknight Curries'),
    (241, 'Compost Club'),
    (248, 'Hand Quilting'),
    (243, 'Jam Makers'),
    (246, 'Bonsai Bench'),
    (242, 'Basket Weavers');

INSERT INTO community_monthly_posts VALUES
    (244, '2025-03-01', 300),
    (243, '2025-08-01', 360),
    (243, '2024-09-01', 150),
    (241, '2025-05-01', 150),
    (243, '2024-08-01', 150),
    (246, '2024-02-01', 300),
    (242, '2025-04-01', 180),
    (241, '2024-05-01', 100),
    (246, '2025-11-01', 360),
    (248, '2025-02-01', 360),
    (242, '2024-04-01', 150),
    (244, '2024-03-01', 200),
    (248, '2024-01-01', 300);
