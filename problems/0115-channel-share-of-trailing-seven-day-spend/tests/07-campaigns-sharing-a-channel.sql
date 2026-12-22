-- name: Campaigns sharing a channel
-- checks: Three search campaigns (two with the same name, all capped at 100.00) next to one social and one email campaign: equal amounts on the same and on different days all count, once each.
INSERT INTO campaigns VALUES
    (61, 'Herb kit launch', 'search'),
    (62, 'Herb kit launch', 'search'),
    (63, 'Orchid care', 'search'),
    (64, 'Herb kit launch', 'social'),
    (65, 'Ivy week', 'email');

INSERT INTO daily_spend VALUES
    (61, '2025-05-29', 100.00),
    (61, '2025-06-01', 100.00),
    (61, '2025-06-02', 100.00),
    (61, '2025-06-05', 100.00),
    (61, '2025-06-08', 100.00),
    (62, '2025-05-29', 100.00),
    (62, '2025-06-01', 100.00),
    (62, '2025-06-02', 100.00),
    (62, '2025-06-05', 100.00),
    (62, '2025-06-08', 100.00),
    (63, '2025-05-29', 100.00),
    (63, '2025-06-01', 100.00),
    (63, '2025-06-02', 100.00),
    (63, '2025-06-05', 100.00),
    (63, '2025-06-08', 100.00),
    (64, '2025-05-30', 100.00),
    (64, '2025-06-02', 100.00),
    (64, '2025-06-03', 100.00),
    (64, '2025-06-09', 250.00),
    (65, '2025-06-04', 100.00),
    (65, '2025-06-06', 75.00);
