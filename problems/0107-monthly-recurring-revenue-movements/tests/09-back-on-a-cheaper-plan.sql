-- name: Back on a cheaper plan in the same month
-- checks: A viewer charged 1599 on 3 March cancels and comes back on the 599 plan on 25 March: March's MRR is 599 (the last charge, not the largest), so March shows a contraction of 1000 and April shows none.
INSERT INTO subscriptions VALUES
    (800, 81, 'premium', '2025-02-03 09:00:00'),
    (801, 81, 'basic',   '2025-03-25 14:00:00'),
    (802, 82, 'basic',   '2025-03-10 11:00:00');
INSERT INTO payments VALUES
    (98004, 800, '2025-02-03 09:00:00', 1599),
    (98001, 800, '2025-03-03 09:00:00', 1599),
    (98005, 801, '2025-03-25 14:00:00', 599),
    (98002, 801, '2025-04-25 14:00:00', 599),
    (98006, 802, '2025-03-10 11:00:00', 599),
    (98003, 802, '2025-04-10 11:00:00', 599);
