-- name: Only two grew
-- checks: One community went from 5,000 posts to 5,001: its growth shows as 0.0 but it did grow. The others stayed level, shrank a little or fell silent in 2025, so the list has two rows.
INSERT INTO communities VALUES
    (251, 'Hand Quilting'),
    (252, 'Jam Makers'),
    (253, 'Bonsai Bench'),
    (254, 'Basket Weavers'),
    (255, 'Wild Foragers');

INSERT INTO community_monthly_posts VALUES
    (251, '2025-01-01', 2500),
    (252, '2025-07-01', 220),
    (254, '2024-09-01', 700),
    (251, '2024-01-01', 2500),
    (255, '2024-03-01', 260),
    (253, '2024-05-01', 410),
    (251, '2024-02-01', 2500),
    (253, '2025-05-01', 405),
    (255, '2025-10-01', 273),
    (251, '2025-02-01', 2501),
    (252, '2025-06-01', 100),
    (252, '2024-06-01', 320);
