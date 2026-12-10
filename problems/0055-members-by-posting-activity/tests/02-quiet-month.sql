-- name: A quiet month
-- checks: Nobody posted in October (only in September and November), so every member is in none and that is the only row; none must not become 1 post.
INSERT INTO users VALUES
    (4101, 'hedge_layer',   'GB', '2024-01-15 10:00:00', 'active'),
    (4102, 'seed_ledger',   'NL', '2024-06-21 18:30:12', 'active'),
    (4103, 'glaze_and_go',  'GB', '2025-03-03 07:45:50', 'active'),
    (4104, 'mossy_steps',   'IE', '2025-08-19 22:10:31', 'active');

INSERT INTO posts VALUES
    (600101, 4101, 'photo', '2025-09-12 09:00:00', NULL),
    (600102, 4101, 'text',  '2025-09-30 23:59:59', NULL),
    (600103, 4102, 'link',  '2025-11-02 14:20:45', NULL),
    (600104, 4103, 'text',  '2025-11-15 06:33:18', NULL),
    (600105, 4103, 'photo', '2025-11-15 06:40:02', NULL);
